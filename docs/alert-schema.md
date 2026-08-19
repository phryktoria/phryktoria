<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# Normalised alert schema

> **Normative schema:** `schemas/v1/alert.schema.json` (ADR-0017). This document is explanatory; on disagreement the schema wins.

Every detector — Suricata, Zeek, `phry-infer`, optional Slips — emits this shape onto
the alert bus. The dashboard and the responder consume only this. Adding a detector must
never require changes to consumers.

## Fields

| Field | Type | Notes |
|---|---|---|
| `schema_version` | int | Mandatory |
| `id` | uuid | Stable, used in audit records |
| `timestamp` | RFC3339 | UTC, from the capture, not wall clock at emit |
| `detector` | enum | `suricata` \| `zeek` \| `infer` \| `slips` |
| `detector_version` | string | Needed for triage after upgrades |
| `severity` | int 1–5 | Normalised across detectors, mapping documented per source |
| `confidence` | float 0–1 | ML detectors populate this; signature detectors default 1.0 |
| `attributions` | array | **Required for ML detectors.** Features that drove the decision, with weights, plus the baseline deviated from. An alert nobody can explain is one nobody can act on — and no surveyor will accept it |
| `tenant_id` | string | Present from v0.1 even with a single tenant |
| `pack` | string | Which domain pack supplied the detection, if any |
| `baseline_state` | enum | `learning` \| `ready` \| `degraded` — ML alerts during `learning` are suppressed by default |
| `category` | string | Coarse taxonomy, mapped to MITRE ATT&CK where possible |
| `signature` | string | Rule name, notice type, or model output label |
| `src` / `dst` | object | `{ip, port, mac, hostname?, asset_ref?}` — `asset_ref` is the inventory `asset_id` where known, per endpoint |
| `proto` | string | |
| `flow_id` | string | Correlates alerts to the same connection |
| `evidence` | object | Detector-specific payload, opaque to consumers |
| `suggested_action` | enum | `none` \| `monitor` \| `block_src` \| `block_flow` |

## Rules

- `suggested_action` is a **suggestion**. Only the responder policy engine decides.
- ML detectors must populate `confidence`; the policy engine may refuse to act below a
  configured threshold, and by default refuses to act on ML alerts at all until a
  baseline period has completed.
- `evidence` is never rendered as HTML without escaping — it contains attacker-controlled
  data by definition.
- Severity mapping tables live beside each detector adapter and are unit-tested.
- An ML alert without `attributions` is a schema violation, not a warning.
- Findings promoted to the evidence store carry their `src.asset_ref`/`dst.asset_ref` and
  `pack`, so a record remains interpretable after the pack that produced it has been
  upgraded.

## Transport

Local Unix socket with a length-prefixed JSON stream, owned by the bus daemon
(ADR-0013). No network transport in v0.x.
Backpressure is per consumer: each consumer has a bounded queue; when a consumer's
queue is full, the lowest-severity events **in that consumer's queue** are dropped
first and a per-consumer drop counter is incremented — dropping silently is a bug.
A slow consumer never affects delivery to the others.
