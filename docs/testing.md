<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# Testing strategy

Three layers, cheapest first. The point of the abstractions in `ARCHITECTURE.md` is that
most correctness can be proven without hardware.

## 1. Unit tests (host, fast)
- Config schema validation: every invalid config must produce a clear error.
- Template rendering: golden files per capture mode.
- Severity mapping per detector adapter.
- Policy engine: TTL expiry, allowlist enforcement, circuit breaker thresholds.

## 2. Contract tests (host, per interface)
Every response backend runs the same suite against the `Responder` contract:
- `block` then `unblock` restores the previous state exactly
- expired TTL results in automatic unblock
- `capabilities()` matches actual behaviour
- dry-run performs no state change, verified by the backend's own inspection path

A backend that cannot pass the contract suite does not ship.

## 3. Image tests (QEMU, then hardware)
- Yocto `testimage`: boots, services start, dashboard responds, dm-verity active.
- Read-only rootfs assertion: writes to `/usr` fail.
- No-default-credentials assertion: first boot generates unique credentials.
- Hardware only: capture throughput, bridge mode failover, mode confirm-or-revert.

## Evidence, packs and entitlements
- Evidence chain: tampering with any record must fail verification, and verification must
  succeed using only the documented open procedure on a machine with no Phryktoria software.
- Time degradation: a record written with a degraded time source must say so.
- Entitlement: expiry must degrade gracefully — detection keeps running, updates stop. A
  test asserts the appliance never stops protecting the network because a licence lapsed.
- Offline verification: entitlement and pack checks must pass with all network interfaces
  down.
- Unsigned pack: refused, with a reason, and no override path exists.
- Core with zero packs installed: builds, boots, detects.

## Benchmarks
`tools/bench-capture.sh` produces the numbers we publish. Reproducible traffic, stated
ruleset, stated hardware. Published figures must be regenerable by a third party — that
honesty is part of the product's positioning.

## What must never be mocked
The enforcement path. Tests that assert blocking works must use a real backend against
real state, even if that state is a network namespace.
