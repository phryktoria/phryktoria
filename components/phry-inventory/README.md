<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: AGPL-3.0-only -->

# phry-inventory

Passive asset inventory and vulnerability correlation. Consumes Zeek metadata and the
alert bus; never sends a packet of its own.

**Licence:** AGPL-3.0-only. **Status:** not implemented. **Milestone:** schema v0.1,
implementation v0.3.

## Why this is a first-class component
Regulation asks for an inventory of computer-based systems (IACS UR E26, IEC 62443,
NIS2), and in OT environments it is the most requested output — ahead of intrusion
detection. It cannot be reconstructed from alert logs after the fact, which is why the
schema lands in v0.1 even though the service does not.

## Responsibilities
- Observe and fingerprint every device: MAC, OUI, addresses, protocols spoken, banners,
  and vendor/model/version where the traffic reveals them
- Classify assets, with the classification rules supplied by the active domain pack
  (an ECDIS in maritime, a PLC in OT — core code knows neither)
- Maintain first-seen, last-seen and a change history per asset
- **Passive CVE correlation:** match stored vendor and version fields against a CVE feed
  and raise findings without ever touching the device
- Flag new devices appearing on a network that had a stable baseline

## Rules
- Strictly passive. No active scanning, ever — it is a selling point in OT, not a
  limitation, and active probing of a vessel or plant network is unacceptable.
- Fingerprinting must degrade gracefully: an unidentified device is recorded as unknown,
  never guessed at with false confidence.
- Every asset record carries a tenant identifier, even in single-tenant deployments.
