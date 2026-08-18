<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# ADR-0011: Evidence store and asset inventory as first-class data

**Status:** accepted
**Date:** 17/08/2026

## Context
Compliance evidence and asset inventory were originally treated as reporting features to be
added once detection worked. Analysis of the target verticals reversed that: IACS UR E26,
IEC 62443 and NIS2 all require an inventory of computer-based systems, and in OT
environments the inventory is the most requested output — ahead of intrusion detection.
Auditors and class surveyors accept documents, not dashboards.

Neither structure can be reconstructed after the fact. An inventory cannot be derived from
alert logs, and a hash chain applied retrospectively proves nothing about earlier records.

## Decision
Three data structures are defined before implementation and every component writes against
them: the **asset inventory** (`docs/inventory-schema.md`), the **evidence store**
(`docs/evidence-store.md`), and the **domain pack** format (`docs/domain-packs.md`).
Tenant identifiers are present from v0.1 even though early releases have one tenant.

Schemas land in v0.1 (task T4b); the services implementing them land in v0.2–v0.3.

## Consequences
- Evidence requires a trustworthy clock and a signing key: the carrier's battery-backed RTC
  and the TPM. Both are revision-A hardware requirements (ADR-0008).
- Inventory is **strictly passive**. No active scanning, ever — active probing of a vessel
  or plant network is unacceptable, and passive-only is a selling point.
- Evidence export is never paywalled. Withholding a customer's own audit evidence is a
  renewal-ending move, whatever the commercial temptation.
- ML alerts must carry attributions, which is a model-output decision rather than a UI one.
- Adding tenant identifiers later would block the MSP variant permanently, so they go in now
  at effectively zero cost.

## Alternatives considered
Reporting layer over existing logs (rejected — cannot produce inventory history or
tamper-evidence); external SIEM for evidence (rejected — defeats offline and air-gapped
operation, which is the target case); deferring inventory to v1.0 (rejected — it is the
highest-value output in the target verticals and the schema is the cheap part).
