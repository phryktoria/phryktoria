<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# AUDIT-001 — Documentation and scaffold audit

**Date:** 2026-08-17 · **Session:** 001 · **Scope:** every file in the repository at scaffold stage.
**Method:** full read of all documents, ADRs, schemas, kas manifests, layer configs, CI workflows and the website. No documents were modified; every disagreement is recorded here instead.

Severity: **[blocking]** = code written before this is resolved will be wrong or will not build. **[should-fix]** = fix before the affected task starts. **[opinion]** = engineering judgement, argue with it freely.

Confidence: findings are **confident** unless marked *(uncertain)*, where I state what I could not verify offline.

---

## 1. Contradictions between documents

### C1. Evidence store implementation date: three documents, three answers — [blocking for planning]
- `ROADMAP.md` never schedules `phry-evidence` implementation at all: v0.1 has "schemas only", and the next mention is v0.5's "compliance evidence engine" (a different thing — reporting, not the store).
- `docs/adr/0011`: "Schemas land in v0.1 (task T4b); the services implementing them land in v0.2–v0.3."
- `components/phry-evidence/README.md`: "implementation v0.2."
- `docs/first-tasks.md` T9b implements it between T9 (v0.2) and T10 (v0.2).

**Recommendation:** ADR-0011 + T9b win — implementation in v0.2. ROADMAP's v0.2 list should gain "`phry-evidence`: hash chain, anchors, verifiable export" and v0.5 should say "compliance evidence *engine* (reporting over the existing store)". An ADR outranks a roadmap list; the roadmap is simply missing a line.

### C2. Domain pack format date: v0.1, v0.3 or v0.5 — [blocking for planning]
- `first-tasks.md` T4b (v0.1): schemas include "the pack manifest".
- `components/phry-packd/README.md`: "format v0.3, implementation v0.5."
- `ROADMAP.md` v0.3 ships a "generic IT domain pack skeleton" — impossible without a format — yet v0.5 says "Signed domain pack format, manifest and verification", i.e. the format arrives *after* the first pack.
- `docs/adr/0010`: "The pack format, its manifest and its signing scheme must exist before the first vertical is built."

**Recommendation:** manifest *schema* in v0.1 (T4b, as first-tasks says); pack loading + dissector plugin boundary in v0.3; entitlement *enforcement* in v0.5. ROADMAP's v0.5 line should read "entitlement system and commercial pack verification", not "format". ADR-0010's constraint is satisfied by the v0.1 schema.

### C3. Dashboard auth: v0.1 or v0.2 — [should-fix]
`ROADMAP.md` lists "auth" under v0.2's dashboard work, but `first-tasks.md` T7 (v0.1) requires "Auth mandatory … anonymous access is impossible", and `docs/config-schema.md` makes `auth_required = false` a schema rejection. **T7 wins** — an unauthenticated network security dashboard must never exist, even for one release. Drop "auth" from the v0.2 line; what lands in v0.2 is *user management* beyond the first-boot credential.

### C4. ADR-0008 contradicts itself: ten requirements, "six requirements" — [should-fix]
The carrier list has ten items; the consequences say "Any of the six requirements missed in revision A means a board respin." Stale text from before ADR-0010 added items 7–10. Trivial to fix, dangerous to leave: a hardware engineer skimming the consequences could treat 7–10 as soft. All ten are load-bearing (the RTC and TPM carry the evidence store's trust claims — ADR-0011).

### C5. `security-architecture.md` hardware-dependency list is missing half the items — [should-fix]
It lists 5 carrier dependencies "required in the first board revision" and omits the battery-backed RTC, intrusion switch, GNSS header and rugged-tier electrical items that ADR-0008 fixes in revision A. The RTC omission is the bad one: `evidence-store.md` says "Trustworthy time is a hardware dependency", so the security-architecture document — the one a reviewer is told to read for "anything security-relevant" — under-states the hardware trust base. It should reference ADR-0008's list rather than carrying its own stale copy.

### C6. Mirror mode on the dev board cannot satisfy its own network requirements — [blocking]
Four statements cannot all hold:
- `ARCHITECTURE.md` capture table: mirror mode = "1× promiscuous, **no IP**".
- `docs/config-schema.md` example: `[management] interface = "eth1"` — a second interface.
- `docs/hardware.md`: the Pi 5 has one onboard NIC, and the USB NIC is "**Only** for `bridge` mode".
- The dashboard must be reachable somehow.

On a single-NIC Pi 5 in mirror mode there is no interface left for management. Either the capture interface also carries management IP (contradicting "no IP"), or mirror mode needs two NICs (contradicting hardware.md). This hits T5 (configd) directly — the schema's defaults encode the answer.
**Recommendation:** make single-interface mirror the documented default (capture + management on the same NIC — a promiscuous interface can carry an IP; "no IP" is a hardening option for SPAN feeds, not a law), with a dedicated management interface as the recommended-when-available configuration. Needs a short ADR before T5.

### C7. Dashboard binding: `0.0.0.0:8443` vs "management interface only" — [should-fix]
`config-schema.md` defaults `dashboard.listen = "0.0.0.0:8443"`; `components/phry-dashboard/README.md` says "Bound to the management interface only." The default should be the management address (which also depends on C6). A security appliance whose UI listens on the capture-side network is exactly the exposure the threat model warns about ("compromise of the appliance itself").

### C8. TPM-dependent features are scheduled before any TPM exists — [blocking]
- T9b (v0.2-era) requires "periodic **TPM-signed** anchors".
- ROADMAP v0.5 requires "Entitlement system bound to **TPM device identity**".
- But the TPM arrives with the CM5 carrier at **v1.0** ("CM5 machine config, TPM-backed identity"), and ADR-0007 states the CM5 has no TPM without the carrier. The Pi 5 development platform has none either.

As written, T9b and v0.5 cannot be completed on any hardware that will exist when they are scheduled.
**Recommendation:** define a **key-provider abstraction** now (ADR): `tpm` | `file` (dev) — evidence anchors and device identity record which provider signed them, and file-backed records are marked as development-grade in the evidence chain (mirroring how degraded time sources are already recorded). Optionally support a cheap SPI TPM hat on the Pi 5 to exercise the real path early. This is a schema-relevant decision (the anchor record must carry the provider), so it must precede T4b.

### C9. GOVERNANCE's permanently-open list omits three of the seven components — [should-fix]
`GOVERNANCE.md` permanently opens `phry-configd`, `phry-responder`, `phry-dashboard`, `phry-infer` — but not `phry-inventory`, `phry-evidence`, `phry-packd`, all of which live in `components/**`, which `LICENSE.md` and `RULES.md` map to AGPL. So they are open *today* but not *committed* open. Perhaps intentional for `phry-packd` (the commercial boundary), but ADR-0011 says "Evidence export is never paywalled" and calls inventory the highest-value output — hard to square with leaving both outside the commitment. Decide explicitly and write it down; ambiguity here is the kind of thing that surfaces as a "rug-pull" accusation later. My recommendation: add evidence and inventory to the list; keep packd's *implementation* open (it's in the repo, AGPL) while pack *content* stays commercial — which is what ADR-0010 already says.

### C10. Release cut point: first-tasks says T11, ROADMAP's v0.1 ends at T8 — [should-fix]
`first-tasks.md`: "At T11 you have v0.1 plus most of v0.2. Stop and cut a release." But T1–T8 (+T4b) *is* the complete v0.1 scope in ROADMAP, and T11 (inventory) is v0.3 scope — so the sentence is wrong twice: the arithmetic ("most of v0.2" — you'd have all of v0.2 and part of v0.3) and, more importantly, the advice. Waiting until T11 to cut the first release contradicts the same paragraph's own principle ("shipping something real early matters more"). **Recommendation:** cut v0.1 after T8, v0.2 after T10. See PLAN.md.

### C11. T2's acceptance criteria conflict with the manifest it builds — [should-fix]
T2: "Get `kas build kas/phryktoria-rpi5-dev.yml` producing a **plain poky image**… with no Phryktoria content yet." But that manifest chain sets `distro: phryktoria` and targets `phryktoria-image-minimal` / `phryktoria-image` — neither of which exists, and neither of which is "plain poky". T2 as written cannot pass against the committed manifests. Either T2 temporarily overrides distro/target (say so in the task), or T3's distro skeleton merges first. PLAN.md restates T2 to build `core-image-minimal` with `distro: poky` via an explicit `--target`/override, documented as temporary.

### C12. Release checklist implies anti-rollback before the hardware for it exists — [opinion]
`release-process.md` step 8 ("Anti-rollback counter incremented…") reads as applying to every release, but there is nowhere durable to keep a counter until the TPM (v1.0) — Pi OTP rows are scarce and irreversible, and a U-Boot env var on removable media protects against nothing. Not a real contradiction (ROADMAP correctly places anti-rollback at v1.0), but the checklist should say "from v1.0".

### C13. ARCHITECTURE's multi-tenancy sentence states the opposite of its intent — [should-fix, trivial]
"The MSP variant is blocked permanently if they are added later" — should read "if they are **not** added **now**". Everyone will understand it; a document this load-bearing still shouldn't contain an inverted sentence.

---

## 2. Gaps — promised, specified nowhere

### G1. Nobody owns the alert bus — [blocking before T7]
The architecture's central element — "normalised alert bus" — has no owning component. There are seven `components/*` and none is a bus. The transport ("local Unix socket, length-prefixed JSON") implies a broker: at least four consumers (dashboard, responder, inventory, evidence) with per-consumer backpressure and "drop lowest-severity first" semantics. That is a real piece of software with a name, a memory budget, and a failure mode — or a deliberate decision to do fan-out differently (e.g. each detector adapter writes to per-consumer sockets, or one consumer persists and others tail). Needs an ADR before T7. My recommendation: a small bus daemon (`phry-busd` or a bus subcomponent of the dashboard's storage writer) with per-consumer bounded queues and drop counters — the "drop lowest-severity first globally" wording in `alert-schema.md` should be relaxed to per-consumer, because a global priority drop across independent consumers is needless complexity.

### G2. The update transport abstraction has no specification — [should-fix before T4b]
`product-strategy.md` §5 and ROADMAP v0.1 both list "update transport abstraction" among the day-one irreversible shapes; ARCHITECTURE describes it in two sentences. No document defines the interface, and T4b's list of schemas omits it. Add it to T4b (interface sketch + signed-bundle-on-media format), or explicitly defer it with a written justification. Given that rule updates (T6, systemd timer) will otherwise hard-code network fetching, deferring quietly means the abstraction arrives after the first thing that should have used it.

### G3. The entitlement format has no document — [should-fix before v0.5, schema by T4b]
Product-strategy §5 calls the entitlement format a decide-now item ("No way to price variants" if deferred); phry-packd's README describes its semantics. No schema, no doc. The *shape* (what an entitlement names, how it binds to device identity, expiry semantics) belongs in T4b alongside the pack manifest; the implementation stays at v0.5.

### G4. Evidence store: finite disk vs "nothing is ever deleted" — [should-fix before T9b]
"Deleting is impossible by construction; retention expires records by refusing to export them" (`phry-evidence/README.md`) — refusing to *export* reclaims zero bytes. An append-only chain on a 256 GB NVMe recording findings, config changes, actions and health transitions for 400 days will be fine in most deployments, but the design must state what happens when it isn't: chain compaction (retain record hashes + anchors, drop payloads past retention) or a hard failure mode (stop recording? stop capture?). "Disk full" on an evidence store is a security event, and its behaviour must be chosen deliberately, not discovered.

### G5. `SECURITY.md` references `docs/security-contact.asc` — the file does not exist — [should-fix]
A vulnerability reporter who wants to encrypt hits a dead reference. Either generate and commit the PGP key (matching the commented-out `Encryption:` line in `security.txt`) or drop the parenthetical until it exists.

### G6. QEMU is load-bearing in testing.md and release-process.md, and nothing defines a QEMU build — [should-fix before T3]
"Image tests pass in QEMU and on raspberrypi5 hardware" is a release gate, but every kas manifest is Pi-only and no `qemuarm64` machine manifest exists. Add `kas/phryktoria-qemuarm64.yml` early — it is also the only way CI can ever run `testimage`, and it can prove dm-verity, read-only rootfs, no-default-credentials and the service stack without hardware.

### G7. `website/**` is missing from the licence map, and the brand assets problem — [should-fix]
RULES.md's licence table covers `layers`, `components`, `docs`, `kas`, `tools` — not `website/`. The HTML files carry no SPDX headers (CSS/JS do, as MIT). T1's REUSE lint will fail on them, so this must be decided at T1. And think before choosing MIT: `mark.svg` is the company logo — MIT-licensing the trademark artwork undercuts the "licence grants no trademark rights" position in GOVERNANCE and the imprint. Recommendation: page content CC-BY-4.0, code MIT (as now), brand images all-rights-reserved with an explicit exception note in the licence map.

### G8. CI as specified cannot run where it is pointed — [should-fix before T2]
The workflows target `ubuntu-24.04` GitHub-hosted runners: ~14 GB free disk, 6-hour job limit. A Yocto image build needs ~100 GB and, cold, many hours. The placeholder TODOs are honest, but the plan must include the real answer (self-hosted runner, or large runners plus an sstate-cache/hash-equivalence server) as its own task, because "CI: build" appears as a v0.1 roadmap item. Note the docs already get one thing right: production signing stays out of CI regardless of runner ownership.

### G9. RAUC-on-Raspberry-Pi integration is unowned — [should-fix before T8]
`meta-rauc` provides the framework, but A/B boot slot selection on a Pi 5 requires tryboot integration (the `autoboot.txt`/`tryboot` mechanism) — typically via `meta-rauc-raspberrypi` (community layer) or equivalent glue in our BSP. No manifest includes such a layer and no doc mentions tryboot. T8 will discover this; better to decide now (my recommendation: pin `meta-rauc-raspberrypi` if its wrynose state is acceptable, else write the glue in `meta-phryktoria-bsp`). *(uncertain: the layer's branch coverage — verify when pinning.)*

### G10. Confirm-or-revert has an unexamined failure mode — [should-fix before bridge work]
Switching `mirror → bridge` re-plumbs the interfaces the operator is connected through. If management rides one of the interfaces being enslaved into `br0`, the operator may be unable to deliver the confirmation, guaranteeing a revert (annoying) — or, worse, the revert path itself depends on networking state that no longer exists (bricking visibility until reboot). The revert must be a local watchdog (systemd timer + last-known-good config snapshot), never anything requiring the network. Probably the intent; nowhere stated. Document it in T5's design.

### G11. Smaller gaps — [should-fix unless noted]
- `docs/config-schema.md` **is corrupted**: the "Rendering targets" table (lines ~103–124) has ~20 lines of the TOML example pasted mid-table, destroying the `[inventory]`→`[storage]` rows. Must be repaired before T5 freezes the schema.
- `alert-schema.md` `asset_ref`: one string field documented as holding "source **and** destination" references. It cannot. Move to `src.asset_ref` / `dst.asset_ref` before T4b freezes the schema.
- `docs/README.md` index omits `config-schema.md`, `alert-schema.md`, `first-tasks.md`, `testing.md`, `coding-standards.md`, `release-process.md`, `development-workflow.md`. [opinion]
- `market-analysis.md` contains raw `<cite index="…">` research-tool artifacts in §3 and §7 — fine internally, must not survive into anything published. [opinion]
- `.gitignore` ignores `*.pem`/`*.key` globally, but `security-architecture.md` commits "public halves only in `keys/dev/`" — which will be `.pem` files. Add a negation (`!keys/dev/*.pub.pem` or similar) at T4 or the dev keys silently never get committed.
- First-boot credentials "printed once on the console" (`build.md`) conflicts eventually with v1.0 "zero-touch commissioning" by a non-specialist on a headless appliance. Not a v0.x problem; note for the commissioning design. [opinion]

---

## 3. Design criticism

### D1. The scaffold is unusually good — said plainly, so the criticism lands with context — [opinion]
The abstraction discipline (modes/backends/detectors), the irreversibility analysis in product-strategy §5, the honest threat model, and the refusal to let enforcement default on are all correct and rare. The criticisms below are within that frame.

### D2. Schema-first is right, but T4b is undersized — [should-fix]
T4b is one task, yet C8, G2, G3 and the `asset_ref` fix all land in it, and every later component writes against its output. It is the single highest-leverage, highest-risk task in v0.1 and the plan should treat it as such (own review pass, explicitly versioned artifacts, example-validation in CI). An error here is the definition of irreversible-if-wrong.

### D3. The evidence store's strongest claim quietly depends on its weakest link — [opinion]
"Verification must be possible … with no Phryktoria software" is the right bar. But verification proves the *chain*; the *time* claims rest on the RTC and the *signing* claims on the key provider (C8). On dev hardware both are software-grade. The docs handle time degradation honestly; extend exactly the same honesty to key provenance in the anchor format (record *which* class of key signed), or the v0.2–v0.5 evidence bundles will imply hardware-backed trust they don't have.

### D4. Five response backends is the right interface and the wrong v1.0 promise — [opinion]
`switch-port` (v1.0) means speaking to arbitrary managed switches — per-vendor auth, session handling, failure semantics — for a segment (vessels, OT) where the switch is often unmanaged or untouchable, and where the responder acting on the switch is precisely what "passive-only is a selling point" argues against culturally. I would demote `switch-port` from v1.0 to v1.x-on-demand and let a design partner's real switch pick the first vendor. The interface already exists; nothing is lost by waiting. (Flagged as a cut candidate in PLAN.md.)
Conversely `firewall-api` (OPNsense first) is well-chosen: one target, real value on mirror-mode deployments.

### D5. The maritime thesis and first-tasks pull in different directions — [opinion]
`market-analysis.md` §11 says weeks 1–4 need "v0.1 running on real hardware and honest benchmarks" and that the E26 buying window is open *now*. But benchmarks are scheduled at v0.3 and the inventory — "the most requested output" in the target vertical — at v0.3 too, with the maritime pack at v1.0. If the commercial thesis is believed, the plan should front-load *demonstrability*: benchmarks as soon as T6 works (a Suricata-only number is honest if labelled), and an inventory demo before the responder's fifth safety property is polished. PLAN.md reorders modestly in this direction without violating the schema-first constraints; the full argument is there.

### D6. Suricata-inline plus bridge mode carries a hidden coupling — [opinion]
In bridge mode, Suricata *is* the forwarding path (af-packet copy-mode ips): the enforcement backend and the capture engine are the same process. A responder "block" via `suricata-inline` means live rule injection into the thing forwarding all traffic — restart/reload semantics become availability-critical (threat-model asset 5). The contract suite in `testing.md` tests backends as state machines; for this backend it must also test forwarding continuity under rule reload. Worth a sentence in the backend's design notes now, a real test later.

### D7. Milestone naming vs component READMEs drift will recur — [opinion]
Four documents state per-component milestones (ROADMAP, first-tasks, component READMEs, ADR-0011) and they already disagree (C1, C2). Pick one owner — ROADMAP — and make the READMEs point at it instead of restating dates. Drift like C1 is otherwise permanent.

---

## 4. kas manifests and layer configs

### K1. `kas/phryktoria-base.yml` will not build: the project repo declares no layers — [blocking]
```yaml
repos:
  phryktoria:
```
With no `layers:` key, kas treats the repository **root** as a single layer; there is no `conf/layer.conf` at the root, so bitbake aborts. It must be:
```yaml
repos:
  phryktoria:
    layers:
      layers/meta-phryktoria-core:
      layers/meta-phryktoria-distro:
      layers/meta-phryktoria-bsp:
```
(BSP arguably only in the machine-specific manifests.) This is beyond the acknowledged branch-pin TODOs.

### K2. `meta-perl` is almost certainly missing — [blocking if confirmed] *(uncertain)*
`meta-security`'s `layer.conf` has historically declared `LAYERDEPENDS` on `perl-layer` (meta-perl) in addition to `openembedded-layer`, `networking-layer` and `meta-python`. The base manifest includes meta-oe, meta-python, meta-networking — not meta-perl. If the wrynose branch keeps that dependency, layer setup fails immediately. Verify against the pinned SHA at T2; adding `meta-perl:` to the meta-openembedded layer list costs nothing.

### K3. The BSP layer depends on `phryktoria-core` — [should-fix]
`meta-phryktoria-bsp/conf/layer.conf`: `LAYERDEPENDS … raspberrypi phryktoria-core`. A machine-tuning layer has no business requiring the application-recipe layer; it blocks exactly the "consume our BSP without our stack" reuse the layer split exists for, and `yocto-check-layer` will exercise the layers independently. Drop it (the distro layer's dependency on core is correct).

### K4. No dedicated dev-keys / debug distinction beyond one variable — [opinion]
`PHRYKTORIA_SIGNING_KEYS = "dev"` is set and consumed by nothing (expected at scaffold stage). When T4 implements it, make the *production* value the one that requires explicit action, and make dev-signed images visibly self-identify (hostname suffix, dashboard banner). Cheap insurance against the classic dev-image-in-production incident.

### K5. Remaining manifest notes — [should-fix]
- No QEMU manifest (G6).
- `meta-rauc` included but no Pi integration layer (G9).
- kas `header: version: 14` requires kas ≥ 4.4 — `docs/build.md` says only "pip install kas"; pin a minimum version when T2 lands.
- All kas files and layer.confs carry `SPDX-License-Identifier` but no `SPDX-FileCopyrightText`; REUSE lint (T1) requires both.
- The `wrynose` branches for all five external repos are asserted by ADR-0003 but nothing here can verify that `meta-openembedded`, `meta-security`, `meta-rauc`, `meta-raspberrypi` all have them. *(uncertain — resolve at T2 pinning; a missing branch on any one of them changes ADR-0003's premise and must go back to the ADR, not be worked around with `master`.)*

---

## 5. Security properties claimed vs achievable

### S1. The chain-of-trust diagram is achievable, with one verification to do — *(uncertain)*
The claim that the dm-verity roothash rides "in the signed kernel command line" holds only if `cmdline.txt` is inside the signed `boot.img` (it normally is — the boot partition image is what gets signed) **and** the initramfs that parses it is also inside. Both are standard for Pi secure boot, but T4 must include a test that *moving* the roothash (tampered cmdline outside the signed image) fails. Also note: Pi secure-boot signing covers the EEPROM-verified `boot.img`; the RAUC-updated partitions must be covered by the same or a chained signature — T8's design must connect the two chains explicitly.

### S2. Anti-rollback: not achievable before the TPM — [confident]
Covered in C12. No durable, attacker-resistant counter location exists on the Pi 5 dev platform (usable OTP is scarce and permanently consumed). Correctly a v1.0 property; docs should stop implying otherwise (release-process step 8, threat-model mitigation list are silent on the timeline).

### S3. "No secrets in the image" — achievable and well-specified — [confident]
First-boot generation to the writable data partition, unique per device, TPM-sealed at v1.0. The Pi's hardware RNG makes first-boot entropy a non-issue. No findings.

### S4. Evidence trust on development hardware is software-grade — see C8/D3.
Not a flaw in the design — a labelling obligation. The design already labels degraded *time*; label degraded *keys* the same way.

### S5. Responder isolation claim needs a mechanism at implementation time — [opinion]
"Responder API isolated from the dashboard process and never exposed beyond localhost" — good, but "localhost" on a device whose dashboard is also local means the isolation boundary is process/user separation + socket permissions, not the network. When T9 lands: separate uid, socket credentials (SO_PEERCRED), systemd hardening (`NoNewPrivileges`, namespaces). The docs claim the property; the plan should carry the mechanism.

---

## 6. first-tasks.md — acceptance criteria that are not objectively testable

| Task | Criterion | Problem | Testable replacement |
|---|---|---|---|
| T2 | "the build is reproducible from a clean tree" | "Reproducible" is undefined — bit-identical output, or clean-tree success? Bit-identical is a serious project of its own. | "a second build from a fresh clone with only `downloads/`+`sstate` shared completes and boots" now; binary reproducibility as a separate later task. |
| T2 | "producing a plain poky image" | Contradicts the committed manifests (C11). | Restated in PLAN.md. |
| T4b | "every later component writes against them rather than inventing its own shape" | Untestable at T4b time — it constrains the future. | Keep as a rule, gate it in review; the testable criterion is "schemas validate the worked examples in each doc, in CI". |
| T5 | "rejected with an actionable message" | "Actionable" is subjective. | "every invalid-config test case's error names the offending key and the accepted values/range." |
| T11 | "appears with an honest confidence level" | "Honest" is subjective. | "classification confidence is emitted per the schema's enum, and devices matching no rule are `unknown` (asserted for a planted mystery device)." |
| T11 | "no packet is ever transmitted by the service" | Testable but under-specified. | "run in a netns with a capture on its only interface for the whole suite: zero frames with the service's source." |

The rest (T1, T3, T4, T6, T7, T8, T9, T9b, T10) are objectively testable as written. T9b additionally inherits C8 (cannot pass as written on TPM-less hardware).

---

## 7. Website

Overall: genuinely good — CSP without `unsafe-inline` that the pages actually satisfy (checked: `relay.js` uses `setAttribute` on SVG presentation attributes, no inline styles or scripts anywhere), correct security headers, valid-looking HTML, RFC 9116 security.txt with Expires and Canonical, no external requests, reduced-motion handled. Findings are minor:

- **W1 [should-fix]** No SPDX headers on the HTML files, and `website/**` absent from the licence map — see G7 (includes the logo-licensing question).
- **W2 [should-fix]** Every page links `https://github.com/outislabs` and `…/outislabs/phryktoria`, and `security.txt` points at GitHub Security Advisories on that repo. `NAMING.md` lists the GitHub orgs under "Reserve immediately", implying they may not exist yet. *(uncertain — no network access to check.)* If unregistered, the security-reporting channel 404s: reserve orgs **before** deploying the site.
- **W3 [should-fix, minor]** Greek text (`Οὖτις`, `Φρυκτωρία`) inside `lang="en"` pages without `lang="el"` on the spans — screen readers will mangle it. One attribute per span fixes it.
- **W4 [should-fix, minor]** `.spec` tables use `<th>` row headers without `scope="row"`; nav styles `[aria-current="page"]` but no page sets it. Both are two-minute accessibility fixes.
- **W5 [opinion]** `404.html` declares `rel=canonical` to itself — meaningless on an error page; drop it.
- **W6 [opinion]** Colophon: "Type set in Palatino and the system UI stack, self-hosted" — nothing is hosted; they're system fonts. Say "no webfonts" — for a site whose selling point is precision, the wording matters.
- **W7 [opinion]** `DEPLOY.md`'s lftp one-liner puts the password in shell history/process list, and `mirror --delete` against `public_html` will delete anything cPanel manages there (AutoSSL validation files under `.well-known/` if present at the wrong moment). Suggest `--exclude` for `.well-known/acme-challenge/` and an lftp bookmark or netrc for credentials.
- Checked and clean: internal links all resolve; sitemap/robots consistent; HSTS/XCTO/XFO/Referrer-Policy/Permissions-Policy present; no cookies; contrast of the muted palette passes AA for its uses; `security.html` timelines match `SECURITY.md` exactly.

---

## 8. What I did not verify (honest limits)

- Existence/state of `wrynose` branches in the five upstream repos, `meta-security`'s exact wrynose LAYERDEPENDS, `meta-rauc-raspberrypi` status — all need network access; all land at T2.
- GitHub org registration status (W2), domain registration status (NAMING).
- GoDaddy shared hosting honouring all `.htaccess` directives (`mod_headers` availability is asserted by the file's own `<IfModule>` guards — which also means headers silently vanish if the module is absent; DEPLOY.md's `curl -sI` check step correctly catches this).
- Throughput figures (200–500 Mbps) — plausible for the platform and ruleset class, but they are exactly the numbers the project has committed to measuring rather than asserting.

## 9. Summary of blocking items

1. **C6 + C8** — two design decisions (management networking in mirror mode; key-provider abstraction) must be made by ADR before T4b/T5 freeze schemas that encode them.
2. **G1** — alert-bus ownership must be decided by ADR before T7.
3. **K1** (+K2 pending verification) — the kas base manifest does not build even setting aside the branch-pin TODOs.
4. **C1/C2** — the roadmap's evidence-store and pack-format lines misstate the agreed sequencing; the plan in PLAN.md resolves both and should be treated as authoritative until ROADMAP.md is amended.
