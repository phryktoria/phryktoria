<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: AGPL-3.0-only -->

# phry-dashboard

LAN-local web UI and API. Single binary with an embedded SPA; no external SIEM.

**Licence:** AGPL-3.0-only. **Status:** not implemented. **Milestone:** v0.1 (minimal).

## Constraints
- Storage is SQLite or DuckDB with an enforced retention policy. Not Elasticsearch —
  it does not fit the memory budget.
- TLS via a device-local CA; certificate fingerprint shown during first-boot setup.
- Authentication is mandatory. No anonymous read, not even on the LAN.
- Bound to the management interface only. No inbound connections from the internet.
- Must degrade gracefully: the dashboard being down never stops detection.
