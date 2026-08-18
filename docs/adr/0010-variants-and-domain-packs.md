<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# ADR-0010: Product variants as domain packs, not product lines

**Status:** accepted
**Date:** 17/08/2026

## Context
The product targets several verticals — maritime first, then industrial OT, MSP, clinical.
Building a separate product per vertical multiplies BOM, certification scope, firmware
images, support and documentation. With CRA obligations applying per SKU, three hardware
variants is closer to five times the work than three, permanently.

## Decision
**One platform, two hardware tiers, many software domain packs.**

- Core firmware is identical across every variant: capture, Suricata, Zeek, alert bus,
  inference runtime, responder, dashboard shell, storage, identity, update and evidence
  pipeline, self-monitoring.
- Hardware tiers are exactly two: *Standard* (12 V, commercial temperature) and *Rugged*
  (9–36 V DC, extended temperature, conformal coating, DIN or marine mount). A third tier
  requires a written business case.
- A **domain pack** is a signed, versioned bundle containing protocol dissectors, detection
  content, asset-classification rules, compliance mappings, report templates, dashboard
  vocabulary and baseline profiles. Adding a vertical means authoring a pack.

If a vertical cannot be served by a pack plus an existing hardware tier, it is a different
product and is not attempted.

## Consequences
- The pack format, its manifest and its signing scheme must exist before the first vertical
  is built, and the dissector interface must be a plugin boundary rather than core code.
- Entitlements naming enabled packs must be bound to the TPM-held device identity and must
  verify fully offline. Without this, packs cannot be sold at all.
- The core stays open (AGPL); packs are the natural commercial boundary. This does not
  narrow the commitments in `GOVERNANCE.md` — everything listed there as permanently open
  remains so.
- Two hardware tiers means two EMC/CE test campaigns and two CRA technical files. Budget
  accordingly; this is the main cost of supporting verticals at all.
- Nine schema and interface decisions must be made before implementation — listed in
  `docs/business/product-strategy.md` §5. They cost nothing now and are expensive later.

## Alternatives considered
Separate products per vertical (rejected — multiplies certification and maintenance beyond
a small team's capacity); a single generic product with no vertical content (rejected —
generic NDR is the segment where Corelight and Stamus already win); configuration profiles
instead of signed packs (rejected — no commercial boundary, no integrity guarantee).
