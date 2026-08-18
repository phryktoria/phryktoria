<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: AGPL-3.0-only -->

# phry-packd

Domain pack and entitlement manager. Verifies signatures, mounts pack content, and decides
which capabilities are enabled on this device.

**Licence:** AGPL-3.0-only. **Status:** not implemented. **Milestone:** format v0.3,
implementation v0.5.

## Domain packs
A signed, versioned bundle carrying protocol dissectors (Zeek/Spicy plugins), detection
content, asset-classification rules, compliance mappings, report templates, dashboard
vocabulary and baseline profiles. See `docs/domain-packs.md` and ADR-0010.

Packs install at runtime and are independent of the firmware release.

## Entitlements
A signed document naming the enabled packs and features, bound to the device identity
certificate held in the TPM.

- Verification is **fully offline**. A vessel on a satellite link or an air-gapped plant
  must never be blocked by a licence check.
- Expiry degrades gracefully: detection keeps running, updates and new reports stop.
  A security appliance must never stop protecting a network because a subscription lapsed.
- The entitlement state is recorded in the evidence store, so what was enabled when is
  reconstructable.

## Rules
- Unsigned or unverifiable packs are refused, with a clear reason. There is no override.
- Pack code runs with the least privilege the plugin boundary allows; a pack is data plus
  sandboxed plugins, never arbitrary root code.
- Core must build and run with zero packs installed.
