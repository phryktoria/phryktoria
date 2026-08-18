<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# Product strategy: variants, differentiation, and what must be decided now

**Date:** 17/08/2026 · **Status:** working document
*Companion to `market-analysis.md`. Estimates are for structuring decisions, not quotes.*

---

## 1. The variant trap, and the only answer that works

Variants kill small hardware companies. Each one multiplies BOM lines, certification
scope, firmware images, support burden, spare-part inventory and documentation. Three
hardware variants is not three times the work — with certification and CRA obligations per
SKU it is closer to five times, permanently.

The answer is the same abstraction discipline applied to the product line:

> **One platform. Two hardware tiers. Many software domain packs.**

- **Platform** — identical firmware, detection stack, dashboard, responder, update system,
  identity and evidence pipeline. Every variant shares it.
- **Hardware tiers** — exactly two: *Standard* (office/rack, 12 V, commercial temp) and
  *Rugged* (DIN or marine mount, 9–36 V DC input, extended temperature, conformal
  coating, no moving parts). A third tier requires a written business case.
- **Domain pack** — software: protocol dissectors, detection content, asset-classification
  rules, compliance mappings, report templates, dashboard vocabulary. Ships as a signed,
  versioned bundle. Adding a vertical is authoring a pack, not building a product.

A domain pack is the unit of vertical expansion. If a vertical cannot be served by a pack
plus an existing hardware tier, the honest answer is that it is a different product and
should not be attempted.

---

## 2. Variant map

Ranked by expected return per unit of effort. Price ranges are hypotheses to be tested,
not commitments.

| # | Variant | Buyer | Regulatory driver | Hardware tier | Device / year |
|---|---|---|---|---|---|
| 1 | **Maritime** | Shipowners, managers, yards, integrators | IACS UR E26/E27, IMO MSC.428(98) | Rugged | €6–12k / €2–4k |
| 2 | **Industrial OT** | Small manufacturers, water and energy utilities, building operators | IEC 62443, NIS2 | Rugged | €2.5–5k / €1–2k |
| 3 | **Compliance evidence** (no hardware) | Other CRA-affected manufacturers | CRA | — | SaaS/licence |
| 4 | **MSP / multi-site** | Managed service providers | Their clients' NIS2 exposure | Standard | €1.2–2k / €600–1k per site |
| 5 | **Clinical / lab** | Clinics, imaging centres, research labs | MDR-adjacent, NIS2, GDPR | Standard | €2–4k / €800–1.5k |
| 6 | **SMB general** | Small offices | None | Standard | €1–1.5k / €500 |
| — | Consumer / prosumer | — | — | — | **Do not build** |

Notes on each:

**1. Maritime.** The thesis (see `market-analysis.md`). Detection is a surveyable
requirement, bandwidth is scarce, cloud is impractical, and the founder is inside the gate.

**2. Industrial OT.** Same rugged hardware, different dissectors and compliance mapping.
Nozomi and Claroty own the top of this market and are priced far above small operators — a
municipal water utility or a 40-person factory is genuinely unserved. Strong second pack,
and it shares most engineering with maritime.

**3. Compliance evidence, sold without hardware.** The most underrated item on this list.
You are building an SBOM, CVE-tracking, signed-update and disclosure pipeline because CRA
forces you to. Thousands of small EU hardware vendors need exactly that and will not build
it. Software margins, no BOM, no certification, and it reuses work you cannot avoid doing.

**4. MSP.** Multi-tenant fleet view, per-client isolation, white-label reporting. Sells
many units per relationship instead of one, at the cost of building real multi-tenancy —
which must be in the data model from the start or it never happens.

**5. Clinical.** Medical devices on flat networks are a genuine problem, and passive
monitoring is often the only option because agents void warranties. Requires DICOM/HL7
awareness and careful GDPR handling of traffic that may contain patient data. Attractive
but do not attempt before maritime is generating revenue.

**6. SMB general.** Only if pull appears from the others.

---

## 3. The core / pack boundary

**Core (identical everywhere):** capture and modes, Suricata and Zeek, alert bus,
inference runtime, responder and backends, dashboard shell, storage and retention,
identity and entitlement, update and evidence pipeline, self-monitoring.

**Domain pack (per vertical, signed and versioned):**

| Element | Example: maritime |
|---|---|
| Protocol dissectors | NMEA 0183/2000, Modbus, IEC 61162-450, OPC-UA |
| Asset classification | ECDIS, VDR, radar, AMS, engine control, crew network |
| Detection content | Rules and models tuned to vessel traffic patterns |
| Compliance mapping | Findings mapped to E26 identify/protect/detect/respond/recover |
| Report templates | Survey evidence pack, class-society vocabulary |
| Dashboard vocabulary | "Bridge segment", not "VLAN 30" |
| Baseline profiles | Expected steady-state per system type |

Packs are where domain expertise becomes a product. They are also the natural boundary for
commercial licensing: the core is open, the packs are commercial.

---

## 4. Twelve capabilities that actually differentiate

Grouped by why they matter. Marked **[design-in]** where retrofitting is expensive or
impossible, which is precisely the point of examining them now.

### Evidence and compliance — the strongest moat

1. **Passive asset inventory** **[design-in]** — every device seen, fingerprinted, classified,
   with first-seen/last-seen and change history. E26 requires an inventory of computer-based
   systems; NIS2 and IEC 62443 assume one. In practice this is the *single most requested
   output* in OT environments, ahead of intrusion detection itself. Needs its own data model
   from day one; you cannot derive it later from alert logs.

2. **Passive vulnerability correlation** **[design-in]** — inventory plus a CVE feed:
   "this PLC is running firmware with CVE-X". Cheap in compute, extremely high in value, and
   directly addresses the vulnerability-monitoring expectations E26/E27 create. Requires the
   inventory to store versions and vendor identifiers, which is a schema decision now.

3. **Compliance evidence engine** **[design-in]** — controls mapped to findings, exported as
   an audit-ready pack. A surveyor or auditor accepts a document, not a dashboard. This is
   the thing customers renew for, and it requires that every finding, config change and
   update carry structured metadata from the moment it is recorded.

4. **Tamper-evident, time-anchored logging** **[design-in]** — hash-chained append-only
   records with periodic signed anchors, on a trustworthy clock. Without this, evidence is
   arguable. Requires a hardware RTC on the carrier and a signing key in the TPM: **hardware
   decisions, revision A**.

5. **Configuration and baseline drift detection** — in OT, "what changed on this network
   since commissioning" is more valuable than any IDS alert. Compares live state to an
   approved golden baseline captured at handover.

### Intelligence — where the founder's research is the advantage

6. **Explainable ML alerts** **[design-in]** — every anomaly ships with the features that
   drove it and the baseline it deviated from. Darktrace-class products are widely disliked
   for opacity; an operator who cannot explain an alert cannot act on it, and a surveyor will
   not accept it. The model must emit attributions, which is a model-architecture and output-
   schema decision, not a UI feature.

7. **On-site baseline learning with an honest cold-start** — a documented learning period,
   visible progress, and no anomaly alerts until it completes. Competitors hide this; making
   it explicit is a credibility asset in a market tired of false positives.

8. **Fleet learning without data egress** — models improve across a customer's fleet by
   exchanging model updates and summary statistics, never raw traffic. For a shipping company
   with 40 vessels on satellite links this is a genuinely novel proposition, it is defensible
   research territory, and it converts a fleet into a compounding asset for the customer.
   Design the model-update pipeline as bidirectional and signed from the start; retrofitting
   is a rewrite.

9. **Deterministic resource budgeting** — hard, published CPU and memory ceilings per
   service, enforced by cgroups, with graceful degradation and visible drop counters. Enables
   type approval, makes behaviour predictable on constrained hardware, and turns the platform's
   limitation into a specification.

### Operations — what makes it deployable and keeps it sold

10. **Fully offline lifecycle** **[design-in]** — rule updates, model updates, licence
    activation and evidence export all work from signed bundles on removable media, with no
    connectivity ever required. Air-gapped OT and disconnected vessels are not an edge case
    here, they are the target. The update transport must be an abstraction from day one.

11. **Zero-touch commissioning** — a non-specialist (a ship's electro-technical officer, not
    a SOC analyst) brings it up in under fifteen minutes: plug in, scan a code, confirm mode,
    done. Deployability is a competitive weapon in markets with no security staff.

12. **Entitlement and licensing bound to device identity** **[design-in]** — signed
    entitlements naming the enabled packs, verified against the TPM-held device key, working
    fully offline. Without this there is no way to sell packs or variants at all. It is
    invisible to engineering value and absolutely load-bearing commercially.

---

## 5. What must be decided now

Irreversible or expensive-to-reverse. Everything else can wait.

### Hardware, carrier revision A
Adding to the list in ADR-0008:

| Requirement | Why it cannot wait |
|---|---|
| Battery-backed RTC | Evidence timestamps must be trustworthy without network time |
| Enclosure intrusion switch | Physical tamper evidence; needs a GPIO and a case design |
| 9–36 V DC input (rugged tier) | Vessel and industrial power; not a firmware change |
| GNSS header (optional fit) | Time and position stamping for maritime evidence |
| Extended-temperature parts, conformal coating (rugged) | Marine and industrial environments; a different BOM, not an option |
| TPM 2.0, bypass relay, PCIe NIC | Already recorded in ADR-0008 |

### Software, before implementation starts

| Decision | Consequence if deferred |
|---|---|
| Asset inventory as a first-class data model | Cannot be reconstructed from alerts later |
| Structured metadata on every finding, change and update | The compliance engine becomes impossible |
| Hash-chained append-only evidence store | Retrofit invalidates all prior records |
| Multi-tenancy in the data model (even if unused in v1) | MSP variant blocked permanently |
| Domain pack format: signed, versioned, with a manifest | Verticals cannot be sold separately |
| Entitlement format bound to device identity | No way to price variants |
| Dissector plugin interface (Zeek/Spicy) | Every vertical becomes a core-code change |
| Model output schema including attributions | Explainability cannot be added afterwards |
| Update transport abstraction (network / removable media) | Offline customers unreachable |

Nine schema and interface decisions. None requires implementation now — only that the
shapes exist before code is written against them.

---

## 6. Packaging and pricing hypotheses

| Tier | Contents | Model |
|---|---|---|
| **Community** | Full firmware, Suricata, Zeek, dashboard, responder, one generic pack | Free, AGPL |
| **Professional** | One domain pack, rule and model feeds, compliance reports, support | Device + annual |
| **Fleet** | Multi-site or multi-vessel management, fleet learning, consolidated evidence | Per-site annual, tiered |
| **Compliance** | Evidence pipeline only, no hardware | Annual licence |

Rules of thumb, to be validated: the subscription should reach the device price within
two to three years, packs are priced per device rather than per site, and the evidence
export is *never* paywalled below the tier a customer bought — withholding a customer's
own audit evidence is the kind of thing that ends renewals.

---

## 7. Sequencing

Nothing above changes v0.1. It changes the shapes v0.1 writes against.

- **v0.1–0.2** — inventory data model, structured finding metadata, evidence store with
  hash chaining, update transport abstraction. Schemas only where implementation isn't due.
- **v0.3** — dissector plugin interface; first domain pack skeleton (generic IT).
- **v0.4** — explainable model output; baseline learning with visible cold start.
- **v0.5** — entitlement system; compliance engine and first report template.
- **v1.0** — maritime pack; rugged hardware tier; zero-touch commissioning.
- **v1.x** — fleet learning; OT pack; MSP multi-tenancy surfaced.

---

## 8. What we deliberately will not build

Recording these so they are not relitigated: a cloud SIEM; endpoint agents; full packet
capture as a headline feature (storage economics do not work on this hardware); active
scanning of OT networks (passive-only is a selling point, not a limitation); a consumer
product; and any hardware tier beyond two.
