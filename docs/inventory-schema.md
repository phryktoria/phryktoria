<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# Asset inventory schema

> **Normative schema:** `schemas/v1/asset.schema.json` (ADR-0017). This document is explanatory; on disagreement the schema wins.

Implemented by `phry-inventory`. Defined in v0.1 because it cannot be reconstructed from
alert logs later.

## Asset record (draft)

| Field | Notes |
|---|---|
| `asset_id` | Stable local identifier |
| `tenant_id` | Present from v0.1 |
| `identifiers` | MAC, OUI, IPv4/IPv6 seen, hostnames |
| `classification` | Type and role — supplied by the domain pack, not core |
| `confidence` | How firmly classified; unknown is a valid, honest answer |
| `vendor` / `model` / `firmware_version` | Populated only where traffic reveals them; **the basis for passive CVE correlation** |
| `protocols` | Observed, with counts |
| `first_seen` / `last_seen` | |
| `segment` | Capture point and VLAN where known |
| `baseline_state` | Approved golden state, for drift detection |
| `changes[]` | Append-only history of field changes with timestamps |
| `cve_matches[]` | Correlated CVEs with matched version and feed date |

## Rules
- **Strictly passive.** No active scanning, probing or fingerprint solicitation, ever.
- Never guess with false confidence. Unknown is recorded as unknown.
- Classification vocabulary comes from the active domain pack; core knows nothing about
  ECDIS or PLCs.
- `changes[]` is append-only — "what changed on this network since commissioning" is the
  question OT operators actually ask.
- CVE correlation is advisory and states its evidence: matched version string, feed date,
  and confidence. A false "you are vulnerable" is expensive.
