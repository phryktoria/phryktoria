<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# ADR-0007: Root of trust, verified boot and hardware dependencies

**Status:** accepted
**Date:** 17/08/2026

## Context
The device is a security appliance with visibility into all LAN traffic and the ability
to block. It must be trustworthy from first boot. The Raspberry Pi platform verifies a
signed `boot.img` against a customer key hash in one-time-programmable fuses, but that
verification stops at the boot image: the rootfs is not covered. The CM5 has no TPM.

## Decision
Extend the chain ourselves: dm-verity over a read-only rootfs with the roothash in the
signed kernel command line, and LUKS on the data partition with the key sealed to a TPM
2.0 or secure element added to the carrier board. Signed RAUC A/B updates with
anti-rollback counters. Development keys for lab builds; production keys in an HSM,
never in CI.

dm-verity and signed boot with development keys are **v0.1 items**, because retrofitting
a verified boot chain later is a rewrite.

## Consequences
- OTP programming is irreversible and the key cannot be changed; compromise of that
  private key is unrecoverable for deployed devices. A documented key ceremony with dual
  control is required before the first production unit.
- Disabling debug output limits failure analysis on returned boards; the RMA policy must
  be decided before fusing anything.
- Physical-attacker resistance is limited by the platform (SDRAM is not scrambled, PCIe
  devices can read memory). The threat model says so explicitly rather than overclaiming.

## Alternatives considered
Unverified rootfs with signed boot only (leaves the largest attack surface unprotected);
software-only key storage (no protection once the rootfs is read); deferring verity to
v1.0 (rewrite risk).
