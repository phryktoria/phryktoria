<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# ADR-0005: Pluggable response backends with a central policy engine

**Status:** accepted
**Date:** 17/08/2026

## Context
Prevention can mean inline drops, local firewall rules, pushing blocks to a gateway
firewall, or disabling a switch port. Each has different capabilities and blast radius.
Automated blocking on an untuned ruleset can take a customer's network down.

## Decision
`phry-responder` separates decision from action. A policy engine consumes the alert bus
and emits intents; backends implement `block / unblock / health / capabilities`.
Backends: `null`, `local-nft`, `suricata-inline`, `firewall-api`, `switch-port`, each a
separate package behind a PACKAGECONFIG.

Safety properties live in the policy engine, not in backends, and are mandatory:
global mode defaulting to `monitor`; TTL on every action; seeded allowlist (gateway,
DNS, management address, operator MAC); rate limit with circuit breaker; append-only
audit log; single-command rollback.

## Consequences
- `null` and `local-nft` ship first specifically to validate the interface cheaply
  before the expensive backends are written against it.
- Adding vendor support is one file, not a cross-cutting change.
- The responder API becomes the highest-value target on the device and is isolated
  from the dashboard process.

## Alternatives considered
Inline drops only (no value on mirror deployments); direct calls from detectors to
firewalls (no central policy, no audit trail, no safety envelope).
