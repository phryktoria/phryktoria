<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# Domain packs

> **Normative schema:** `schemas/v1/pack-manifest.schema.json` (ADR-0017); the signing scheme is ADR-0018 (detached signature — the draft below showing an inline signature field is superseded). This document is explanatory; on disagreement the schema wins.

The unit of vertical expansion (ADR-0010). Adding maritime, industrial OT or clinical
support means authoring a pack — never changing core code.

## Contents

```
pack.d/<name>-<version>/
├── manifest.json          name, version, schema version, signature, dependencies
├── dissectors/            Zeek/Spicy plugins for domain protocols
├── detection/             Suricata rules, Zeek scripts, model bundles
├── classification/        asset classification rules for phry-inventory
├── compliance/            control framework mappings (E26, IEC 62443, NIS2…)
├── reports/               report templates for the evidence engine
├── vocabulary/            dashboard labels — "bridge segment", not "VLAN 30"
└── baselines/             expected steady-state profiles per system type
```

## Manifest (draft)

```json
{
  "schema_version": 1,
  "name": "maritime",
  "version": "1.2.0",
  "requires": { "core": ">=1.0.0", "zeek": ">=7.0" },
  "provides": ["dissectors", "classification", "compliance", "reports"],
  "protocols": ["nmea0183", "nmea2000", "iec61162-450", "modbus", "opcua"],
  "compliance_frameworks": ["IACS-UR-E26", "IACS-UR-E27"],
  "signature": "<detached signature over the content digest>"
}
```

> **Known flaw in this draft, fix at T4b:** a `signature` field *inside* the manifest
> covering only the content digest leaves `name`, `version` and `requires`
> unprotected. The schema must use a detached signature over the canonicalised
> manifest plus content digests (see `docs/PLAN.md` T13).

## Rules

- Signed by the vendor key; unsigned packs are refused with a clear reason and no override.
- A pack is **data plus sandboxed plugins**, never arbitrary root code.
- Core must build, boot and detect with zero packs installed.
- Packs install at runtime and version independently of the firmware.
- Pack installation, upgrade and removal are recorded in the evidence store.
- A pack may add detections and vocabulary. It may **not** relax a safety property in
  the responder — mode defaults, TTLs, allowlists and the circuit breaker are core.

## Commercial boundary

The core is AGPL and permanently open (`GOVERNANCE.md`). Packs are the natural commercial
boundary: a vertical's dissectors, tuned content and compliance mappings are where domain
expertise becomes a product. The generic IT pack ships open, so the free product is
genuinely useful on its own.
