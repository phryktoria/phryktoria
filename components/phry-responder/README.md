<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: AGPL-3.0-only -->

# phry-responder

Policy engine plus pluggable response backends. Decides *whether* to act; backends
decide *how*.

**Licence:** AGPL-3.0-only. **Status:** not implemented. **Milestone:** v0.2.

## Backend interface
```
block(target, ttl, reason) -> ActionResult
unblock(action_id)         -> ActionResult
health()                   -> Health
capabilities()             -> {dry_run, granularity, max_ttl}
```

Backends: `null`, `local-nft`, `suricata-inline`, `firewall-api`, `switch-port` — each a
separate package behind a PACKAGECONFIG.

## Safety properties (in the engine, never delegated to a backend)
- Global mode `monitor` | `dryrun` | `enforce`, defaulting to `monitor`
- TTL on every action, with automatic expiry
- Allowlist seeded at first boot: gateway, DNS, management address, operator MAC
- Rate limit and circuit breaker: N actions in M minutes freezes the engine and alerts
- Append-only audit log carrying the triggering event ID
- Single-command rollback of all active actions

This is the highest-value target on the device. Its API is isolated from the dashboard
process and never exposed beyond localhost.
