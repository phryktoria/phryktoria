<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# Market analysis: Phryktoria / Outis Labs

**Date:** 17/08/2026 · **Status:** working document
*Not investment or legal advice. Financial figures are estimates for structuring the
decision, not quotes. Validate every number before committing capital.*

---

## 1. Verdict first

**The horizontal product — "an open-source network security monitor for LANs" — is
unlikely to be profitable as a hardware business.** That market is squeezed from below
by free software, from the side by bundled features in equipment people already own, and
from above by funded vendors with the same open-source engine and a decade of head start.

**The vertical product — cyber-resilience monitoring for vessel networks — is a real
business, and it is one that a very small number of people in the world are positioned to
build.** It has a regulatory driver with dates attached, physical constraints that
neutralise the cloud competition, buyers who are used to paying five figures per vessel,
and a certification path that acts as a moat rather than an obstacle.

The recommendation is not to abandon the open project. It is to treat the open project as
the credibility and engineering asset, and to make the maritime vertical the commercial
thesis rather than a later "expansion".

---

## 2. What is actually being sold

Three distinct things, with different economics. Confusing them is the most common way
open-core hardware companies fail.

| Product | Buyer | Revenue | Role |
|---|---|---|---|
| Phryktoria (open source) | Engineers, homelabs, researchers | €0 | Credibility, contributor pipeline, free QA, sales funnel |
| The appliance | SMB, integrators, later shipowners | One-off hardware margin | Necessary, low margin, high liability |
| Subscription | Same | Recurring | **This is the business** |

The appliance is not the product. The recurring service — curated rules, signed model
updates, fleet management, compliance evidence, support — is where the margin is. Every
successful company in this category monetises the subscription and treats the hardware as
a delivery mechanism.

---

## 3. Competitive landscape

### Tier 1 — Free and self-hosted (competes on price: zero)

| Competitor | What it is | Why people choose it | Weakness Phryktoria can exploit |
|---|---|---|---|
| Security Onion | Full NSM distro, Suricata + Zeek + Elastic | Mature, huge community | x86, heavy, no appliance, no verified boot |
| Clear NDR Community (formerly SELKS) | Stamus's open edition | Suricata-native, polished | Software only; you supply hardware and lifecycle |
| Malcolm (Idaho National Lab) | Dockerised NSM suite | Strong OT/ICS focus, free | Container sprawl, no immutability story |
| OPNsense / pfSense + Suricata | Firewall with IDS plugin | Already deployed, free | Router CPU contention, no ML, no fleet management |
| Arkime | Full packet capture | Best-in-class PCAP | Storage-hungry, not a detector |

**Implication:** you cannot sell software here. Anything you charge for must be something
these cannot give: hardware, lifecycle, compliance evidence, and someone accountable.

### Tier 2 — Prosumer / small-business appliances (competes on price and polish)

**Firewalla** is the direct analogue and the benchmark: an ARM-based inline appliance,
Suricata under the hood, app-driven, multi-gigabit at the top of the range, priced in the
low hundreds. *[VERIFY current pricing and throughput before any positioning claim.]*

**Ubiquiti UniFi** is the more dangerous one, because it isn't a competitor — it's a
bundle. IDS/IPS ships inside gateways customers already bought. "Free with the router you
own" beats "a second box" for most of this segment, permanently.

**Implication:** do not enter this segment. A CM5 appliance cannot beat Firewalla on price
or throughput, and cannot beat UniFi on being already installed.

### Tier 3 — Enterprise NDR (competes on capability and brand)

<cite index="107-1">Corelight commercialises Zeek and Suricata into enterprise-grade sensors, with premium pricing and quote-based sensor/throughput licensing; Stamus Networks builds NDR on Suricata and Zeek with an open-source community edition, transparent detection logic, and accessible quote-based pricing.</cite> <cite index="115-1">Stamus positions Clear NDR as built on Suricata and cites use by financial institutions, government agencies, and NATO cybersecurity exercises.</cite> <cite index="112-1">Corelight describes its platform as open-core NDR powered by Zeek, Suricata and YARA.</cite>

Others: Darktrace, Vectra AI, ExtraHop, Arista NDR, Cisco Secure Network Analytics.

**Implication — read this twice.** Corelight and Stamus have already executed the exact
strategy in this repository: open engine, commercial packaging, curated rules, enterprise
support. They are funded, staffed, and years ahead. **Competing horizontally against them
is not a plan.** Their weakness is not technology; it is that they sell to organisations
with a SOC, at prices that assume one, and they need somewhere to send the data.

### Tier 4 — OT / ICS and maritime (competes on domain and certification)

| Competitor | Focus | Note |
|---|---|---|
| Nozomi, Claroty, Dragos | Industrial OT | Enterprise pricing, land-based, heavy |
| Cydome, ScanFish/maritime-specific vendors | Maritime cyber | Small field, mostly services + cloud dashboards |
| Class societies (DNV, LR, ABS, BV) | Certification, not products | **Partners, not competitors** |

**Implication:** this tier is thin, expensive, and gated by domain knowledge and class
approval. Gates are bad news for entrants — unless you are already inside the gate.

---

## 4. Where Phryktoria genuinely differs

Honest separation of real advantages from things that merely sound like advantages.

### Real

1. **Immutable, verified, reproducible firmware.** Verified boot, dm-verity, signed A/B
   updates and an SBOM per release. Most competitors in Tiers 1–2 ship a general-purpose
   Linux on writable media. This is invisible to a homelab buyer and decisive to a class
   surveyor or a CRA auditor.
2. **CRA-native from day one.** SBOM, CVE tracking, coordinated disclosure, signed
   updates and a declared support period are in the design, not retrofitted. From
   December 2027 every competitor selling into the EU needs this. Many small vendors will
   not manage it.
3. **On-device inference, no data egress.** Detection that runs entirely on the appliance,
   with nothing leaving the site. For EU data-sovereignty buyers and for disconnected
   environments this is not a feature, it is the entry condition.
4. **Founder's domain position.** Maritime IoT engineering, an existing DNV type-approval
   track record, and doctoral work in exactly the constrained-edge-inference problem the
   product needs solved. This is the only advantage on this list that a competitor cannot
   buy or copy within a year.

### Not real (do not build the pitch on these)

- *"Open source"* — so are Security Onion, SELKS/Clear NDR Community, Suricata, Zeek and
  Malcolm. Openness is table stakes here, not differentiation.
- *"AI-based detection"* — every vendor in Tiers 3–4 claims this. It differentiates only
  where it runs on-device and disconnected.
- *"Raspberry Pi based"* — a liability in enterprise sales, not a selling point. Expect to
  argue about it in every procurement conversation.
- *"Cheaper"* — competing on price against a bundled feature is a losing position.

---

## 5. The hardware ceiling, stated commercially

Suricata on four Cortex-A76 cores with a tuned ruleset gives roughly 200–500 Mbps
sustained, less on TLS/HTTP-heavy traffic. Commercially this means:

- **Excluded:** any site with a 1 Gbps+ WAN that expects full inspection. That is most
  modern offices, and increasingly most homes.
- **Viable:** segment monitoring rather than perimeter; branch and remote sites;
  OT/industrial segments (typically low-bandwidth, high-value); **vessel networks**, where
  satellite backhaul makes 200 Mbps generous.

This constraint is exactly why the maritime and OT direction is not a consolation prize —
it is where the hardware ceiling stops being a limitation.

---

## 6. Unit economics (estimates — validate before committing)

### Bill of materials, ~100 units

| Item | Estimate |
|---|---|
| CM5 16 GB | €110–130 |
| Custom carrier board | €40–70 |
| NVMe 256 GB | €20–30 |
| TPM 2.0 / secure element | €3–8 |
| Bypass relay + passives | €10–20 |
| Enclosure, cooling, PSU | €35–60 |
| Assembly and test | €20–40 |
| **Total** | **€240–360** |

At 1,000 units expect €190–260. This is not a low-cost device: the Firewalla-class
competitor retails near your BOM.

### Non-recurring engineering

| Item | Estimate |
|---|---|
| Carrier board design + 2 revisions | €15,000–40,000 |
| EMC / CE testing (EN 55032/35, LVD) | €8,000–25,000 |
| CRA technical documentation | €10,000–30,000 |
| Notified body, **if** classified as an important product | €15,000–50,000+ |
| Trademark (EU, Classes 9 + 42) | €1,500–3,500 |
| Maritime type approval (DNV/LR), if pursued | €30,000–80,000+ |

**Total before the first unit ships: €50,000–150,000 horizontally; €80,000–230,000 with
maritime type approval.**

### Pricing and break-even

| Scenario | Device | Annual subscription | Units for €150k gross |
|---|---|---|---|
| SMB horizontal | €1,200 | €600 | ~170 devices + renewals |
| OT / industrial | €2,500 | €1,200 | ~80 |
| Maritime per vessel | €6,000–12,000 | €2,000–4,000 | **~20 vessels** |

Twenty vessels is one mid-sized fleet operator. One hundred and seventy SMB customers is a
sales organisation you do not have. That difference is the entire argument of this
document.

---

## 7. Regulatory tailwinds

Regulation is the most reliable demand generator in this market, because it converts
"should" into "must" with a date attached.

### CRA (EU)
Reporting obligations from **11 September 2026**, main obligations from **11 December
2027**. Every competitor selling hardware into the EU must produce SBOMs, handle
disclosure, and ship security updates. Small vendors shipping writable Debian images have
a genuine problem; you have a build system that produces the evidence automatically.
**Sell the evidence, not just the box.**

### NIS2 (EU)
Expands cybersecurity obligations to a large population of mid-sized entities and their
supply chains — organisations that now need detection capability but cannot afford
Tier 3 pricing or staff a SOC. This is the horizontal segment's only real opening.

### IACS UR E26 / E27 (maritime) — the important one

<cite index="99-1">IACS published UR E26 "Cyber Resilience of Ships" and UR E27 "Cyber Resilience of On-Board Systems and Equipment"; the revised versions superseded the originals and apply to new ships contracted for construction on and after 1 July 2024.</cite> <cite index="100-1">UR E26 covers five functional aspects — identify, protect, detect, respond and recover — across design, construction, commissioning and the operational life of the ship, while UR E27 sets minimum security capabilities for systems and equipment and is aimed at third-party equipment suppliers.</cite>

Three consequences:

1. **"Detect" is now a surveyable requirement**, not a recommendation. Somebody must
   supply the detection capability on board.
2. <cite index="106-1">E27 compliance is increasingly written into procurement contracts; suppliers who cannot demonstrate a vulnerability disclosure policy and an update mechanism risk exclusion from bids.</cite> Phryktoria already has both, documented, in the repository.
3. <cite index="104-1">The first E26/E27 newbuilds entered service through 2024 and 2025, and by mid-2026 their first cyber-relevant surveys are beginning.</cite> The buying window is open now, not in 2028.

---

## 8. The maritime wedge

Why this specific vertical, stated as falsifiable claims:

- **Constrained bandwidth is the norm.** Satellite backhaul makes cloud-dependent NDR
  impractical and expensive. On-device detection is not a differentiator here, it is the
  only workable architecture.
- **Air-gapped and disconnected operation is required**, not optional. Competitors built
  around a cloud console cannot follow.
- **The hardware ceiling stops mattering.** Vessel network segments do not run at 10 Gbps.
- **Buyers already pay five figures per vessel** for equipment and certification, and
  approve capex against class requirements rather than IT budgets.
- **Certification is a moat.** Type approval is expensive and slow — which protects you
  once you have it, and the founder has already led one through DNV.
- **Distribution exists.** Class societies, shipyards, integrators and system suppliers are
  channels, not gatekeepers, for a supplier who already speaks the language.

**Risks specific to this vertical:** long sales cycles (12–24 months), dependence on a
small number of large customers, an obvious conflict-of-interest question with the
founder's current employer that must be resolved cleanly and in writing before any
customer conversation, and type-approval costs that arrive before revenue.

---

## 9. Business model, ranked

1. **Maritime appliance + annual compliance subscription.** Highest margin, defensible,
   slowest to first revenue. The thesis.
2. **OT/industrial segment monitoring** for small operators priced out of Nozomi/Claroty.
   Same product, broader market, more competition.
3. **Compliance-evidence subscription decoupled from hardware** — SBOM, CVE tracking and
   update attestations as a service for other CRA-affected manufacturers. Software margins,
   no BOM, and it reuses the build system you already need. Underrated.
4. **Support and integration services** around the open project. Immediate revenue, does
   not scale, funds the rest.
5. **SMB horizontal appliance.** Do this only if 1–3 create pull from that direction.
6. **Consumer/prosumer.** Do not. Firewalla and UniFi own it.

---

## 10. Risks, ranked

| Risk | Severity | Mitigation |
|---|---|---|
| Solo founder cannot sustain a distro, an appliance, CRA obligations and sales | **Critical** | Scope freeze; second maintainer before v1.0; consider services revenue first |
| CRA important-product classification forces notified-body assessment | High | Determine classification now; it changes cost and timeline |
| Corelight/Stamus move down-market | High | Vertical depth they will not follow into |
| Throughput ceiling excludes most sites | High | Target segments where it does not bind |
| Certification costs land before revenue | High | Pre-sell to a design partner before type approval |
| Conflict of interest with current employer | High | Resolve in writing before any customer contact |
| AGPL deters an enterprise buyer | Medium | Commercial licence path already exists via the CLA |
| Raspberry Pi perceived as non-industrial | Medium | Industrial enclosure, type approval, published MTBF |
| Open project attracts users but no contributors | Medium | Expected; do not plan around community labour |

### Kill criteria
Decide these now, while it is cheap to be honest:
- No design partner or letter of intent within 12 months of a working v0.3 → the vertical
  thesis is wrong; fall back to services.
- CRA classification requires a notified body **and** no revenue is in sight → do not
  manufacture; licence the firmware to an existing hardware vendor instead.
- Measured throughput lands below 150 Mbps with a realistic ruleset → the platform is
  wrong; move to a stronger SoC before designing a carrier board.

---

## 11. Ninety-day validation plan

Cheap, ordered, and designed to kill the idea early if it deserves killing.

1. **Weeks 1–4.** Get v0.1 running on real hardware and publish honest benchmarks. Nothing
   below matters without measured numbers.
2. **Weeks 2–6.** Ten structured conversations: three ship operators or managers, three
   maritime system integrators, two class-society cyber leads, two OT operators. Ask what
   they do today for E26 "detect", what it costs, and what evidence a surveyor accepts.
   Do not pitch. Listen for whether the pain is real.
3. **Weeks 4–8.** Determine CRA classification with counsel; get the trademark clearance
   moving.
4. **Weeks 6–10.** Price discovery: put €6,000/vessel + €2,500/year in front of three
   prospects and watch the reaction rather than the words.
5. **Weeks 8–12.** Resolve the employer conflict-of-interest question in writing.
6. **Week 12.** Decide: pursue the vertical, pivot to compliance-evidence services, or keep
   the project purely open source and enjoy it. All three are respectable outcomes.

The open project continues regardless. It costs little, it compounds, and it is the thing
that makes the commercial conversation credible.

---

## 12. Bottom line

The vision makes sense. The *stated* vision — a general-purpose open-source LAN security
monitor sold as a device — does not, commercially: that market is defended from every
direction, and being right about the technology will not save it.

The same firmware, aimed at vessel and OT networks where bandwidth is scarce, connectivity
is unreliable, regulation is now explicit, and the founder has genuine domain access,
becomes a business with a plausible path to €200k–500k of annual recurring revenue within
three to four years, at a scale one person plus contractors can actually operate.

Build the open project for credibility. Sell compliance and detection into the vertical
where nobody else can follow.
