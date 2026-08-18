<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# ADR-0014: Management networking per capture mode

**Status:** accepted
**Date:** 18/08/2026

## Context
Four statements could not all hold (AUDIT-001 C6): the architecture said mirror mode
means "1× promiscuous, no IP"; the config example assumed a second management
interface; the hardware doc said the Pi 5's USB NIC is only for bridge mode; and the
dashboard must be reachable somehow. On a single-NIC Pi 5 in mirror mode that left
no interface for management at all. Separately, the dashboard's example default
bound to `0.0.0.0:8443` while its README promised "management interface only"
(AUDIT-001 C7) — on a security appliance, listening on the capture-side network is
exactly the exposure the threat model warns about.

The config schema's shipped defaults encode the answer, so this had to be decided
before T5 freezes them. Decided by the founder in session 001
(the internal operations log, answer 2).

## Decision
**Single-NIC mirror is the default.** An empty config puts capture and management on
the same interface: the promiscuous capture interface also carries the management
IP. "No IP on the capture interface" is demoted from a law to a **hardening
option**, valid only when a dedicated management interface exists.

- A **dedicated management interface** is supported and recommended when available
  (`[management].interface` set to a distinct NIC — on the Pi 5, the USB NIC may
  serve as either the bridge second port *or* a dedicated management port;
  `docs/hardware.md` is amended accordingly).
- **SPAN-ingress caveat, documented prominently:** many switches disable ingress on
  mirror ports — the SPAN port delivers copied traffic but drops everything the
  device transmits. On such switches single-NIC management is unreachable; the
  operator must enable ingress forwarding on the mirror port or use a dedicated
  management interface. This goes in `docs/hardware.md` and the deployment docs,
  before the first user discovers it in the field.
- **The dashboard — and every management service — binds to the management
  address**, never `0.0.0.0`. The config schema expresses this symbolically
  (`listen = "management:8443"`), resolved by `phry-configd` to the address on the
  management interface, which in the single-NIC default is the capture interface's
  address. Binding to all interfaces is a schema validation error. This fixes
  AUDIT-001 C7.
- In **bridge mode**, management defaults to an address on `br0`; a dedicated third
  interface is recommended. Confirm-or-revert must never depend on management
  reachability — the revert is a local watchdog (AUDIT-001 G10, designed at T5,
  proven at T14).

## Consequences
- The simplest possible deployment — one Pi, one cable to a SPAN port with ingress
  enabled — works with an empty config, which is what `docs/config-schema.md`'s
  "every field has a default" principle promises.
- The hardened topology (no-IP capture + dedicated management NIC) remains fully
  supported for dedicated SPAN feeds; it is a documented option, not the default.
- A management IP on the capture interface means the appliance is addressable from
  the monitored network in the default topology. Mitigations: management services
  bind only to the management address, `allow_from` restricts sources, and the
  dashboard requires TLS + auth from v0.1. The threat model's "compromise of the
  appliance" scenario should name this trade-off explicitly.
- `docs/config-schema.md` (management defaults, dashboard binding),
  `ARCHITECTURE.md` (capture table), and `docs/hardware.md` (USB NIC role,
  SPAN-ingress caveat) are amended in the same change as this ADR.

## Alternatives considered
- **Mandatory second NIC for mirror mode** — contradicts the one-NIC Pi 5 reference
  platform, raises the entry cost of the open project, and buys nothing for users
  whose switch forwards ingress on mirror ports. Rejected as default; kept as the
  recommended-when-available configuration.
- **No-IP capture always, management via console/serial only** — unusable for a
  product whose primary output is a web dashboard. Rejected.
- **Management over a VLAN subinterface on the capture NIC** — still transmits on
  the mirror port (same SPAN-ingress problem), adds switch configuration the
  target user may not control, and complicates the "empty config works" promise.
  Not pursued for v0.x; nothing in this decision precludes it later.
