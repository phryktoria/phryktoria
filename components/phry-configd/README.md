<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: AGPL-3.0-only -->

# phry-configd

Owns `/etc/phryktoria/config.toml` — the single source of truth — validates it against a
JSON schema, and renders every downstream configuration file: systemd-networkd units,
`suricata.yaml`, Zeek node config, responder policy.

No other component is configured by hand. Nothing else writes these files.

**Licence:** AGPL-3.0-only. **Status:** not implemented. **Milestone:** v0.1.

## Responsibilities
- Schema validation with actionable error messages (a wrong config must not brick a boot)
- Template rendering per capture mode (`mirror`, `bridge`)
- Confirm-or-revert on mode change, with a timeout and automatic rollback
- Atomic apply: render, validate, swap, reload — never partial state
