<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: AGPL-3.0-only -->

# phry-evidence

Tamper-evident, time-anchored record of everything that matters: findings, configuration
changes, responder actions, updates and pack installations.

**Licence:** AGPL-3.0-only. **Status:** not implemented. **Milestone:** schema v0.1,
implementation v0.2.

## Why it exists
A dashboard does not satisfy a surveyor or an auditor; a document does. Everything a
customer renews for — compliance evidence, incident reconstruction, proof that an update
was applied — depends on records that can be shown not to have been altered.

## Design
- Append-only, hash-chained records. Each entry commits to its predecessor.
- Periodic anchors signed with a device key held in the TPM.
- Timestamps from the carrier's battery-backed RTC, with GNSS time where fitted. Network
  time is used as a hint, never as the sole source.
- Export produces a self-contained, verifiable bundle: records, chain, anchors, and the
  public key needed to check them.

## Rules
- **Never paywall a customer's own evidence.** Export is available in every tier.
- Deleting is impossible by construction; retention expires records by refusing to export
  them, and the chain records the expiry.
- Verification must work on a third party's machine with no Phryktoria software beyond a
  documented, open verification procedure.
