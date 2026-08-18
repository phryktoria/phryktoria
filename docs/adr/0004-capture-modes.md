<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# ADR-0004: Capture topology as runtime-selectable modes

**Status:** accepted
**Date:** 17/08/2026

## Context
A switch does not forward other hosts' unicast traffic to an ordinary port. The device
therefore needs either a SPAN/mirror port or an inline position. Both are wanted:
mirror for safe deployment, inline for real prevention. Handling both with conditionals
throughout the codebase would multiply complexity and break unpredictably on upgrades.

## Decision
Two supported modes, `mirror` and `bridge`, selected in `/etc/phryktoria/config.toml`
and applied by `phry-configd`, which renders networkd units and the Suricata capture
configuration from templates. Adding a mode means adding a template, not a branch.

Switching into `bridge` uses confirm-or-revert: if the operator does not confirm within
a timeout, the previous mode is restored automatically.

Gateway/router mode is **out of scope**. It has one hypothetical implementation, so it
does not get an abstraction now; if it ever ships, the capture layer is refactored then.

## Consequences
- `bridge` mode requires a second NIC. On the Pi 5 that means USB3 (with a documented
  throughput penalty); on the CM5 carrier it must be PCIe.
- `bridge` mode makes the device a single point of failure — a hardware fail-open
  bypass relay is required on the product carrier board.
- Benchmarks must be published per mode; they will differ.

## Alternatives considered
Mirror only (safe, but "prevention" becomes a request to another device); inline only
(unsafe first deployment); separate images per mode (doubles the release matrix).
