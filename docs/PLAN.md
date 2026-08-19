<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# PLAN — execution plan through v1.0

**Date:** 2026-08-17 · **Written by:** session 001 · **Authoritative alongside:** `ROADMAP.md` (milestone scope), `docs/first-tasks.md` (T1–T11 definitions), `docs/AUDIT-001.md` (findings referenced as C/G/K/D/S/W numbers).

Where this plan and ROADMAP/first-tasks disagree, the disagreement is deliberate, argued in AUDIT-001, and summarised in §2 below. Until ROADMAP.md is amended (task T0.1), this plan is the working order.

**How to read a task entry:**
`ID — goal [milestone]` then: **Needs** (prerequisite task IDs) / **Blocks** / **Done when** (objective criteria) / **Est** (sessions; one session ≈ one focused working sitting) / **Constrained by** (ADRs, schemas, security properties) / **Irreversible** (yes ⇒ extra review before merge) / **Proof** (QEMU | hardware | host | n/a).

A "session" estimate excludes build wall-clock time; Yocto tasks assume a warm sstate after the first build.

---

## 1. Session conventions (all phases)

- Every session ends by writing its entry in the internal operations log. No exceptions, including failed sessions.
- Every session starts by reading `RULES.md`, the previous log entry, and the task's row here.
- Tasks marked **Irreversible: yes** require: the change reviewed against the constraining ADR line-by-line, an explicit "Security impact" analysis, and a human approval recorded in the internal operations log before merge.
- No task may begin while a task it **Needs** is incomplete, except doc-only preparation.

---

## 2. Deliberate changes to the first-tasks ordering

1. **T0 (new) precedes everything.** AUDIT-001 found decisions (key provider C8, alert-bus ownership G1, management networking C6) that are *encoded into schemas* by T4b/T5. Deciding them after freezing schemas is the definition of the irreversibility mistake the project's own strategy document warns about.
2. **T4b moves up, immediately after T1.** It needs no build system, it is the highest-risk task in v0.1 (AUDIT D2), and every component consumes its output. There is no reason to serialise it behind three Yocto tasks.
3. **v0.1 releases after T8, not T11** (AUDIT C10). ROADMAP's own v0.1 scope ends at T8; "ship early" is the project's stated value; the maritime validation plan (market-analysis §11) needs a bootable v0.1 in weeks, not months.
4. **A first honest benchmark lands right after T6** (new T6b), not at v0.3. The kill criterion "below 150 Mbps → wrong platform" (market-analysis §10) must be evaluated **before** the carrier board is designed and before months are invested in v0.2/v0.3. A Suricata-only, mirror-mode number with a stated ruleset is honest if labelled as such. This is the cheapest information with the highest decision value in the whole plan.
5. **QEMU manifest + testimage (new T2b) lands with the distro skeleton**, because CI and every image test depend on it (AUDIT G6).
6. **Inventory (T11) stays v0.3 but is pulled ahead of bridge/inline work** within the phase — it is the highest-demand output in the target vertical (ADR-0011) and it derisks the demo story for design-partner conversations (AUDIT D5). Bridge mode ships in the same milestone regardless.
7. **Cut candidate — flagged, not cut:** `switch-port` backend demoted from v1.0 to v1.x-on-demand (AUDIT D4). Decision needed from the founder; the v1.0 scope below assumes the demotion.
8. **Cut candidate — flagged, not cut:** Slips container (v1.0). It serves the "full" image only, adds an OCI runtime to the maintenance surface, and no target vertical asks for it. Keep the PACKAGECONFIG seam, ship it only if a real user asks. v1.0 scope below retains podman but treats Slips as stretch.

Everything else in first-tasks survives unchanged.

---

## Phase 0 — Decisions and repairs (before any implementation)

### T0.1 — Resolve AUDIT-001: correction pass over existing docs [v0.1]
**Needs:** nothing — the five session-001 questions were answered by the founder on 2026-08-17 ("Answers received" in the internal operations log) · **Blocks:** T0.2, T4b, T5
**Done when:** every [blocking] and [should-fix] finding in AUDIT-001 §§1–2 is either fixed in the named doc or explicitly rejected in a written note; `config-schema.md` table corruption repaired; ROADMAP amended per C1/C2/C3/C10; ADR-0008 "six"→"ten"; GOVERNANCE scope decided (C9).
**Est:** 1 · **Constrained by:** RULES.md rule 7 (ADR per structural change) · **Irreversible:** no (but it gates ones that are) · **Proof:** n/a

### T0.2 — Decision ADRs 0012–0014 [v0.1]
**Needs:** T0.1 · **Blocks:** T4b, T5, T7, T9b
**Done when:** three **accepted** ADRs exist (all three decisions made by the founder in session 001): **0012** key-provider abstraction (`tpm`|`file`, `file` default for dev, SPI TPM hat path supported from v0.2, provider class recorded in evidence anchors and device identity — AUDIT C8/D3); **0013** alert-bus ownership and fan-out model (per-consumer bounded queues, drop counters — AUDIT G1); **0014** management networking per capture mode (single-NIC mirror default, dedicated management interface optional, SPAN-ingress caveat documented — AUDIT C6, fixes C7 default binding).
**Est:** 1 · **Constrained by:** ADR-0005, ADR-0007, ADR-0011, threat model assets 1–4 · **Irreversible:** **yes** — these shapes enter the v0.1 schemas · **Proof:** n/a

### T0.3 — Reserve namespaces; stand up org plumbing [v0.1, human-executed]
**Needs:** nothing · **Blocks:** T1 (CLA bot needs the org), W3 (site links), OS1
**Done when:** GitHub org `phryktoria` created (sole, canonical — decision of 2026-08-18, session-001 "Answers received" answer 6: `outislabs`/`outis-labs`/`outis` are taken by an active third party; no company org is created at all), domains per NAMING.md, crates.io/PyPI/npm names reserved; `security@`/`conduct@`/`hello@outislabs.com` deliver (AUDIT W2 — superseded by answer 6; DEPLOY.md §4).
**Status 2026-08-18:** `outislabs.com` + mailboxes exist; **`github.com/phryktoria` org created by the founder** — T1's CLA bot and repo push are unblocked. Outstanding: phryktoria domains + alternate spellings, package registries (stub-publish rather than empty-squat on PyPI/crates.io); W4 website deploy additionally waits on the T0.1 link rewrite and W3 legal pages.
**Est:** human task, not a session · **Constrained by:** NAMING.md (no public announcement before trademark clearance — reservation ≠ announcement) · **Irreversible:** no · **Proof:** n/a

---

## Phase 1 — v0.1 "It boots and it sees"

### T1 — Repository hygiene [v0.1]
**Needs:** T0.3 (CLA bot; can start without and finish after) · **Blocks:** everything (first commit)
**Done when:** per first-tasks + AUDIT amendments: git initialised; SPDX headers on **every** file including website HTML and the licence-map decision for `website/**` (AUDIT G7/W1); `LICENSES/` populated; REUSE lint passes; DCO check + CLA bot block a test PR; `.gitignore` dev-key negation added (AUDIT G11).
**Est:** 1–2 · **Constrained by:** ADR-0002, LICENSE.md, RULES.md rules 2/5 · **Irreversible:** partially (licence choice for website/brand assets — decide deliberately) · **Proof:** host (CI lint)

### CI1 — Lint-tier CI [v0.1]
**Needs:** T1 · **Blocks:** nothing (but every PR benefits)
**Done when:** GitHub-hosted runners run REUSE, DCO, markdown link check, shellcheck, kas-file YAML validation on every PR. Cheap tier only — no Yocto here (AUDIT G8).
**Est:** 1 · **Constrained by:** release-process "what CI must never do" · **Irreversible:** no · **Proof:** host

### T4b — Data-model schemas, v1 (schemas only) [v0.1]
**Needs:** T0.1, T0.2 · **Blocks:** T5, T7, T9, T9b, T11, T22 — every component
**Done when:** versioned JSON Schemas exist for: alert (with `src.asset_ref`/`dst.asset_ref` fix), asset inventory, evidence record + anchor (with key-provider field), pack manifest, **entitlement shape** (AUDIT G3), **update-transport bundle format sketch** (AUDIT G2); tenant IDs everywhere; every worked example in the docs validates in CI; schema-version/migration policy stated.
**Est:** 2–3 · **Constrained by:** ADR-0010, ADR-0011, ADR-0012/0013 (new), product-strategy §5 — all nine decisions land here or are explicitly deferred in writing · **Irreversible:** **yes — the most irreversible task in the plan** · **Proof:** host (CI validation)

### T2 — kas manifests build [v0.1]
**Needs:** T1 · **Blocks:** T2b, T3
**Infrastructure (decided 2026-08-19):** builds run on a remote builder, not the
development laptop — an on-demand cloud VM (Hetzner CCX-class, dedicated vCPU,
create→build→snapshot→delete lifecycle; `downloads/`+`sstate-cache/` persist in
the snapshot), driven over SSH + tmux via `tools/remote-build.sh` (written in
this task). The builder clones the public repo anonymously and holds no
credentials or keys beyond throwaway dev signing keys (T4). Whether the
long-term builder is a rented dedicated server or an on-premise machine is
deliberately deferred to CI2, when nightly always-on requirements make the
cost comparison real; the workflow layer is identical across all three.
**Done when:** K1 fixed (repo `layers:` mapping), K2 verified/fixed (meta-perl), K3 fixed (BSP layerdep); all branches pinned to SHAs; `kas build` of a temporary `distro: poky` / `core-image-minimal` override completes and boots on a Pi 5 (restated per AUDIT C11); second build from fresh clone (shared downloads/sstate) succeeds; kas minimum version documented. If any upstream lacks a wrynose branch, **stop and amend ADR-0003** — do not improvise.
**Est:** 1–2 (+build time) · **Constrained by:** ADR-0003, RULES.md rule 4 · **Irreversible:** no · **Proof:** hardware (boot)

### T2b — QEMU machine + testimage harness [v0.1]
**Needs:** T2 · **Blocks:** CI2, all image tests
**Done when:** `kas/phryktoria-qemuarm64.yml` builds; `bitbake -c testimage` boots it and runs a trivial assertion; documented in `docs/testing.md`'s terms (AUDIT G6).
**Est:** 1 · **Constrained by:** docs/testing.md layer 3 · **Irreversible:** no · **Proof:** QEMU (that's the point)

### T3 — Distro definition [v0.1]
**Needs:** T2 · **Blocks:** T4, T6, image recipes
**Done when:** per first-tasks (read-only, trimmed features, no debug-tweaks in non-dev); plus `phryktoria-image-minimal` skeleton exists so the committed manifests build without overrides.
**Est:** 1–2 · **Constrained by:** meta-phryktoria-distro README posture list · **Irreversible:** no · **Proof:** QEMU + hardware

### T4 — dm-verity + signed boot (dev keys) [v0.1]
**Needs:** T3 · **Blocks:** T8
**Done when:** per first-tasks; **plus** tampered-cmdline test (AUDIT S1); `tools/provision-dev-keys.sh` exists; dev-signed images self-identify visibly (AUDIT K4); public dev keys actually committable (gitignore fix from T1).
**Est:** 2–3 · **Constrained by:** ADR-0007, security-architecture chain diagram, RULES.md rule 1; **"ask, don't assume" list: anything touching the boot chain** · **Irreversible:** **yes** (boot-chain design; dev keys themselves are throwaway) · **Proof:** dm-verity failure path in QEMU; signed-boot path hardware-only

### T5 — phry-configd [v0.1]
**Needs:** T4b, T0.2 (ADR-0014) · **Blocks:** T6, T7
**Done when:** per first-tasks with AUDIT amendments: `config-schema.md` repaired first; error messages name key + accepted values (testable restatement, AUDIT §6); dashboard default binding = management address per ADR-0014 (C7); revert logic documented as network-independent (G10 — even though bridge itself is v0.3, the config shapes land now).
**Est:** 3–4 (first Go component: repo layout, recipe, unit tests, golden templates) · **Constrained by:** config schema, ADR-0004, coding-standards (Go rules) · **Irreversible:** config schema semi-frozen from here (migrations exist but are cost) · **Proof:** host unit tests + QEMU apply-path

### T6 — Suricata integration [v0.1]
**Needs:** T3, T5 · **Blocks:** T6b, T7
**Done when:** per first-tasks (bbappend over meta-security recipe, EVE JSON, af-packet from configd, rule-update timer — timer design must go through the update-transport shape from T4b, not hard-code fetching, AUDIT G2).
**Est:** 2 · **Constrained by:** ADR-0006, update-transport sketch · **Irreversible:** no · **Proof:** QEMU (pcap replay) + hardware

### T6b — First honest benchmark [v0.1] *(new)*
**Needs:** T6 · **Blocks:** carrier-board go/no-go (H1); informs kill criterion
**Done when:** `tools/bench-capture.sh` exists; mirror-mode Suricata-only throughput measured on the reference Pi 5 with stated ruleset and reproducible traffic; number published in `docs/hardware.md` labelled "Suricata-only, v0.1"; compared against the 150 Mbps kill threshold (market-analysis §10).
**Est:** 1–2 · **Constrained by:** testing.md benchmark rules ("regenerable by a third party") · **Irreversible:** no · **Proof:** hardware only

### T7 — Alert bus + minimal dashboard [v0.1]
**Needs:** T4b, T5, T6, ADR-0013 · **Blocks:** T9, T9b, T12
**Done when:** per first-tasks (bus per ADR-0013, Suricata adapter, SQLite retention, TLS + mandatory auth, alerts visible, anonymous impossible); severity-mapping table unit-tested per alert-schema rules.
**Est:** 3–4 · **Constrained by:** alert schema v1, ADR-0013, dashboard README constraints, threat model asset 3 · **Irreversible:** bus wire-format yes (schema-versioned) · **Proof:** QEMU

### T8 — RAUC A/B updates (dev keys) [v0.1]
**Needs:** T4, plus AUDIT G9 decision (tryboot integration route) · **Blocks:** R0.1
**Done when:** per first-tasks (broken update rolls back unattended); update chain explicitly connected to boot chain (AUDIT S1 note); bundle install recorded in a way the future evidence store can backfill (write the event to a journal now, promote later).
**Est:** 2–3 · **Constrained by:** ADR-0007, security-architecture update section · **Irreversible:** slot/partition layout **yes** — changing it later means reflash, not update · **Proof:** hardware (tryboot); partial QEMU

### CI2 — Build-tier CI [v0.1]
**Needs:** T2b; runner infrastructure decided in session 001: **hybrid** — hosted runners for the lint/QEMU-light tier on every PR; a self-hosted box builds images on push-to-main + nightly only, and **never on fork PRs** (self-hosted runner on a public repo is an attack surface; require approval for outside workflows) · **Blocks:** release gating
**Done when:** every PR gets the hosted-tier checks; push-to-main/nightly gets a QEMU image build + testimage on the self-hosted runner with persistent sstate; `yocto-check-layer` for all three layers; hardware-image build at least nightly. CI provably has no signing keys beyond dev (release-process rule), and fork-PR workflows provably cannot reach the self-hosted runner.
**Est:** 2 (+infra setup outside sessions) · **Constrained by:** "what CI must never do" · **Irreversible:** no · **Proof:** host/QEMU

### CI3 — cve-check + SBOM automation [v0.1]
**Needs:** CI2 · **Blocks:** R0.1
**Done when:** weekly + per-release `cve-check` with triage recording ("not affected" + reason persisted in-repo); SPDX SBOM per image build attached to release artifacts; failure of either fails the pipeline (sbom.md).
**Est:** 1–2 · **Constrained by:** docs/compliance/sbom.md, cra.md standing obligations · **Irreversible:** no · **Proof:** host

### R0.1 — Release v0.1 [v0.1] *(moved: after T8, per AUDIT C10)*
**Needs:** T1–T8, T4b, CI1–CI3 · **Blocks:** phase 2 psychologically, nothing technically
**Done when:** release-process checklist executed end-to-end (minus production signing and anti-rollback, explicitly waived in the notes as dev-keyed pre-release); tag signed; CHANGELOG written; SBOM + GPL source archives published.
**Est:** 1 · **Constrained by:** release-process.md · **Irreversible:** no · **Proof:** both

**Phase 1 total: ~20–26 sessions.**

---

## Phase 2 — v0.2 "Context and the response contract"

### T9 — Responder: policy engine + null + local-nft [v0.2]
**Needs:** T7 · **Blocks:** T9b (audit feed), T15, T16
**Done when:** per first-tasks (all six ADR-0005 safety properties; contract suite passes both backends; TTL expiry auto-unblocks); isolation mechanism implemented, not just claimed (separate uid, socket perms, systemd hardening — AUDIT S5); monitor-default asserted by test (coding-standards).
**Est:** 4–5 · **Constrained by:** ADR-0005, alert schema, testing.md contract suite, RULES.md rule 3; **"ask, don't assume": response backend interface changes** · **Irreversible:** backend interface contract **yes** · **Proof:** host contract tests + QEMU netns for local-nft (testing.md: enforcement path never mocked)

### T9b — Evidence store [v0.2]
**Needs:** T4b, T7, ADR-0012 · **Blocks:** T23
**Done when:** per first-tasks, **amended per AUDIT C8**: anchors signed by the configured key provider, provider recorded per record; third-party verification procedure documented and exercised on a clean machine; disk-exhaustion behaviour implemented per ADR-0016 (chain compaction; decided by the founder 2026-08-18 — high-water mark, compaction records, in-retention full-disk stop; the payload-elided record representation lands in the T4b schema); degraded time source recorded (evidence-store.md).
**Est:** 3–4 · **Constrained by:** evidence schema v1, ADR-0011, ADR-0012 · **Irreversible:** **yes** — record format + chain rules; first production chain is forever · **Proof:** host + QEMU (RTC absence = degraded-time path is actually the QEMU case)

### T10 — Zeek recipe + integration [v0.2]
**Needs:** T7 · **Blocks:** T11, T18
**Done when:** per first-tasks (conn.log produced; notices reach dashboard via bus adapter); recipe maintenance burden documented (ADR-0006 consequence).
**Est:** 3 (Zeek is a heavy build; recipe ownership is real work) · **Constrained by:** ADR-0006 · **Irreversible:** no · **Proof:** QEMU + hardware

### T12 — Dashboard v2: search, retention, user management [v0.2]
**Needs:** T7 · **Blocks:** nothing hard
**Done when:** alert search/filter; retention policy enforcement visible; multi-user with roles (admin/viewer); ROADMAP's v0.2 "auth" line reinterpreted per AUDIT C3 as user management.
**Est:** 2–3 · **Constrained by:** dashboard README constraints · **Irreversible:** no · **Proof:** QEMU

### R0.2 — Release v0.2 [v0.2]
**Needs:** T9, T9b, T10, T12 · **Est:** 1 · rest as R0.1.

**Phase 2 total: ~13–16 sessions.**

---

## Phase 3 — v0.3 "Inventory, packs, inline"

Order within phase per AUDIT D5: inventory and the pack skeleton first (demo value for design partners), then bridge/inline.

### T13 — Dissector plugin interface + generic IT pack skeleton [v0.3]
**Needs:** T4b (manifest schema), T10 · **Blocks:** T11 (classification rules), T24, T28
**Done when:** Zeek/Spicy plugin boundary defined and documented; a signed generic-IT pack loads from `pack.d/`, delivers classification rules + detection content; unsigned pack refused with reason, no override (testing.md); manifest signature covers **the manifest itself** — AUDIT note: the draft in domain-packs.md has the signature *inside* manifest.json over "the content digest", leaving name/version/requires unprotected; fix to detached signature over canonicalised manifest+digests at schema level (belongs to T4b, verified here).
**Est:** 3–4 · **Constrained by:** ADR-0010, pack manifest schema, packd README sandbox rules · **Irreversible:** **yes** — pack format compatibility promise starts here · **Proof:** QEMU

### T11 — Asset inventory + CVE correlation [v0.3]
**Needs:** T4b, T10, T13 (classification via pack) · **Blocks:** T23 (inventory evidence), demo story
**Done when:** per first-tasks with AUDIT §6 testable restatements (netns zero-transmit assertion; planted-unknown-device assertion); CVE feed consumed per update-transport shape (`local`/`bundle`, no default egress — config-schema).
**Est:** 3–4 · **Constrained by:** inventory schema v1, ADR-0011 (strictly passive) · **Irreversible:** no (schema already frozen) · **Proof:** QEMU with replayed pcaps + hardware on a real test LAN

### T14 — Bridge mode + confirm-or-revert [v0.3]
**Needs:** T5, ADR-0014 · **Blocks:** T15
**Done when:** ROADMAP scope; revert is provably network-independent (pull the management cable mid-switch: device reverts — AUDIT G10); Pi 5 USB-NIC path documented with measured penalty.
**Est:** 2–3 · **Constrained by:** ADR-0004 · **Irreversible:** no · **Proof:** hardware only (real interfaces, real failure)

### T15 — suricata-inline backend [v0.3]
**Needs:** T9, T14 · **Blocks:** —
**Done when:** contract suite passes; **plus** forwarding-continuity-under-rule-reload test (AUDIT D6).
**Est:** 2 · **Constrained by:** ADR-0005, ADR-0006 · **Irreversible:** no · **Proof:** hardware

### T16 — firewall-api backend (OPNsense) [v0.3]
**Needs:** T9 · **Done when:** contract suite passes against a real OPNsense VM; credentials in TPM-backed store path (config-schema: never in config.toml). **Est:** 2 · **Irreversible:** no · **Proof:** QEMU + OPNsense VM

### T17 — Published per-mode benchmarks [v0.3]
**Needs:** T14, T15, T6b · **Done when:** mirror and bridge numbers on both NIC configs, full stack, published per hardware.md's honesty rules; third party can regenerate. **Est:** 1–2 · **Proof:** hardware only

### R0.3 — Release v0.3 · **Est:** 1

**Phase 3 total: ~14–18 sessions.**

---

## Phase 4 — v0.4 "The ML detector"

### T18 — Zeek feature extractor [v0.4]
**Needs:** T10 · **Blocks:** T19 · **Done when:** conn.log features extracted at bounded memory with drop counters; golden-file tested. **Est:** 2 · **Constrained by:** ADR-0006, coding-standards (fuzz the Zeek log reader) · **Irreversible:** feature vector definition versioned with models — semi · **Proof:** host

### T19 — phry-infer service [v0.4]
**Needs:** T18, T4b · **Blocks:** T21
**Done when:** ONNX runtime service (Rust/C++ per coding-standards) with hard memory ceiling enforced by cgroups (product-strategy #9); emits alert schema with **mandatory attributions** (schema violation without — alert-schema); `baseline_state` honoured: no ML alerts during `learning`.
**Est:** 4–5 · **Constrained by:** ADR-0006, alert schema attribution rules, infer README honesty requirements · **Irreversible:** model-output schema **yes** (already in T4b — verified here) · **Proof:** host + QEMU

### T20 — Training repository + signed model pipeline [v0.4]
**Needs:** T19 shape agreement · **Done when:** separate repo; versioned, signed model artifacts; provenance doc; evaluation-limits statement drafted (ADR-0006 consequence — public-dataset caveat). **Est:** 2–3 · **Irreversible:** signing/versioning scheme yes · **Proof:** host

### T21 — Baseline learning UX + explainability surfacing [v0.4]
**Needs:** T19, T12 · **Done when:** visible learning progress; attributions rendered (escaped — alert-schema evidence rule); cold-start honesty per product-strategy #7. **Est:** 2 · **Proof:** QEMU

### R0.4 — Release v0.4 · **Est:** 1

**Phase 4 total: ~11–14 sessions.**

---

## Phase 5 — v0.5 "Commercial machinery"

### T22 — Entitlement system [v0.5]
**Needs:** T4b (entitlement schema), T13, ADR-0012 · **Blocks:** T28 (commercial packs)
**Done when:** signed entitlements bound to device identity **via the key-provider abstraction** (TPM on CM5, file-backed dev — AUDIT C8); fully offline verification (all interfaces down — testing.md); expiry degrades gracefully (detection never stops — packd README); state changes recorded in evidence.
**Est:** 3 · **Constrained by:** ADR-0010, ADR-0012, packd README · **Irreversible:** **yes** — entitlement format is a commercial promise · **Proof:** QEMU (offline assertion) + hardware TPM path at v1.0

### T23 — Compliance evidence engine + first report template [v0.5]
**Needs:** T9b, T11, T13 · **Done when:** findings/config/actions mapped to a control framework via pack-supplied mappings; exported audit pack renders from a template; export never paywalled (ADR-0011 — asserted by test, not policy). **Est:** 3–4 · **Constrained by:** ADR-0011, evidence schema, domain-packs compliance/ dir · **Irreversible:** report evidence semantics semi · **Proof:** QEMU

### T24 — Pack signing + authoring toolchain [v0.5]
**Needs:** T13 · **Done when:** `tools/` can author, sign, verify a pack; signing keys handled per security-architecture (production pack key in HSM path documented, never CI). **Est:** 2 · **Irreversible:** key hierarchy yes · **Proof:** host

### R0.5 — Release v0.5 · **Est:** 1

**Phase 5 total: ~9–11 sessions.**

---

## Phase 6 — v1.0 "Product-grade" (+ hardware track H, which starts much earlier)

### H1 — Carrier board: freeze requirements, engage designer [starts during Phase 1–2]
**Needs:** T6b (kill-criterion check **before** spending NRE) · **Blocks:** H2
**Done when:** all **ten** ADR-0008 requirements confirmed with the board designer (AUDIT C4 fixed first); RMA/debug-UART policy decided (ADR-0007 consequence); TPM part selected (SPI, SLB9670-class); design contract signed.
**Est:** 1 session prep + human/vendor time · **Constrained by:** ADR-0008, ADR-0010 tiers; **"ask, don't assume": CM5 carrier dependencies** · **Irreversible:** **maximally** — respin = money + months · **Proof:** hardware

### H2 — Carrier rev A bring-up + `phryktoria-cm5` machine config [v1.0]
**Needs:** H1, T25 interlocks · **Done when:** board boots our image; TPM, RTC, bypass relay, intrusion GPIO all exercised by an acceptance script; second NIC at PCIe line rate. **Est:** 3–5 + vendor cycles · **Irreversible:** rev A is rev A · **Proof:** hardware only

### H3 — EMC/CE campaigns, two tiers [v1.0, human/vendor]
**Needs:** H2 (standard), rugged BOM variant · **Done when:** test reports for EN 55032/35 + LVD per tier; CRA technical file references them. **Est:** vendor time; 1 session of documentation each · **Irreversible:** yes (cert scope) · **Proof:** lab

### T25 — CM5 machine config, TPM identity, LUKS data partition [v1.0]
**Needs:** H2, ADR-0012 · **Done when:** ROADMAP scope: TPM-sealed LUKS key; per-device X.509 generated in-TPM at manufacture (security-architecture); key provider switches to `tpm` and evidence anchors upgrade transparently.
**Est:** 3–4 · **Constrained by:** ADR-0007, ADR-0012 · **Irreversible:** **yes** · **Proof:** hardware (CM5 + carrier)

### T26 — Production signing, key ceremony, OTP, anti-rollback [v1.0]
**Needs:** T25, human: HSM procured, ceremony doc drafted · **Blocks:** any production unit
**Done when:** documented dual-control key ceremony executed; customer key hash fused on a sacrificial board first; anti-rollback counter in TPM NV, tested (AUDIT S2 resolved here and only here); RMA policy published (ADR-0007).
**Est:** 2–3 + ceremony · **Constrained by:** ADR-0007, security-architecture, release-process; **"ask, don't assume": signing keys, OTP fuses — every step human-approved** · **Irreversible:** **absolutely — OTP is forever** · **Proof:** hardware

### T27 — Zero-touch commissioning [v1.0]
**Needs:** T25, T5 · **Done when:** non-specialist bring-up <15 min per product-strategy #11; resolves first-boot-credential/headless conflict (AUDIT G11 note). **Est:** 2–3 · **Proof:** hardware, timed with a naive user

### T28 — Maritime domain pack [v1.0]
**Needs:** T13, T22, domain expertise sessions · **Done when:** NMEA 0183/2000, IEC 61162-450, Modbus dissectors; vessel classification vocabulary; E26/E27 compliance mapping; survey report template; validated against recorded vessel traffic from the design partner.
**Est:** 5–8 (the real number depends on design-partner data access) · **Constrained by:** ADR-0010, pack schema, inventory schema · **Irreversible:** no (packs version independently) · **Proof:** hardware + partner data

### T29 — Rugged tier BOM + build variant [v1.0]
**Needs:** H2 · **Done when:** rugged BOM diff documented; same firmware boots; environmental delta noted for H3. **Est:** 1 + vendor · **Proof:** hardware

### R1.0 — Release v1.0 [v1.0]
**Needs:** all above + C-track complete · **Done when:** full release-process checklist including production signing and anti-rollback increments; declared support period published (C3 decision); CRA technical file complete.
**Est:** 2 · **Proof:** both

**Phase 6 total: ~20–30 sessions + vendor/lab calendar time (the long pole is H1→H3, which is why H1 starts in Phase 1–2).**

---

## Continuous track C — Compliance (runs alongside all phases)

- **C1 — CRA classification with counsel** [Phase 1, human] — determines notified-body need; a kill-criterion input (market-analysis). **Done when:** written counsel opinion on class. Blocks nothing technically, changes everything commercially.
- **C2 — CRA technical file skeleton** [Phase 2] — structure per cra.md; grows with each release. **Est:** 1, then amortised into releases.
- **C3 — Declared support period decision** [before first commercial sale] — must reconcile with wrynose EOL April 2030 (ADR-0003); if >2030, schedule the mid-life LTS migration as a named Phase 7 task **now** in the roadmap amendment. Human decision, 1 session to document.
- **C4 — Disclosure drill** [Phase 3] — run one synthetic vulnerability end-to-end through SECURITY.md's timeline including a 24 h CSIRT early-warning dry run (cra.md reporting table). **Est:** 1.
- **C5 — Greek CSIRT designation confirmed** [Phase 2, human] — cra.md open item.

## Continuous track OS — Open-source operations

- **OS1 — CLA finalised by counsel** [before first external PR — hard gate, ADR-0002] — human + 1 session to wire the bot. The repo must not accept outside contributions until done.
- **OS2 — Release cadence automation** [Phase 2] — monthly rebuild pipeline of the release branch (release-process cadence). **Est:** 1.
- **OS3 — Issue triage + templates live** [Phase 1, with T0.3] — labels, SECURITY.md advisory flow enabled. **Est:** part of T1.
- **OS4 — Second maintainer** [by v1.0 — MAINTAINERS.md commitment; also the coding-standards key-review rule is currently unsatisfiable ("if no second maintainer exists yet, it waits" — meaning every key-touching change waits on the founder's explicit review turn)]. Human.

## Continuous track W — Website

- **W1 — SPDX/licence pass on website files** — folded into T1 (AUDIT G7/W1).
- **W2 — Accessibility + wording fixes** [Phase 1, anytime] — lang tags, scope attrs, aria-current, 404 canonical, colophon (AUDIT W3–W6). **Est:** ½.
- **W3 — Legal pages completed** [before site announcement, human+counsel] — imprint on incorporation, privacy TODOs (retention period, controller identity). Site can *deploy* before *announcement* (NAMING.md gate is the trademark clearance).
- **W4 — Deploy to GoDaddy** [after T0.3 + W2] — per DEPLOY.md including its verification checklist; lftp credential/exclude fixes (AUDIT W7). **Est:** ½ + human (cPanel).
- **W5 — security.txt annual refresh** — recurring; expiry 2027-08-17; add PGP key and uncomment `Encryption:` when G5 is resolved. Calendar item, not a session.

---

## 3. Dependency spine (critical path)

```
T0.1 → T0.2 → T4b → T5 → T6 → T7 → T9 → T9b → T23
              ↘ T2 → T2b → T3 → T4 → T8 → R0.1
T6 → T6b → H1 → H2 → T25 → T26 → R1.0
T10 → T13 → T11 / T22 → T28
```
The single most consequential early sequence is **T0.2 → T4b**: every irreversible schema flows through it. The commercial critical path is **T6b → H1** (kill-criterion before NRE) and **H1 → H3** (vendor calendar time), which is why hardware engagement starts in Phase 1–2 despite CM5 firmware being Phase 6.

## 4. Rough totals

~90–120 working sessions to v1.0, excluding human/vendor/counsel calendar time, which — not the engineering — is the likely long pole (carrier design, EMC, trademark, CLA counsel, CRA classification). Phases 1–3 (~50 sessions) produce everything needed for design-partner conversations; that is the milestone that matters commercially (market-analysis §11), and this plan front-loads it.
