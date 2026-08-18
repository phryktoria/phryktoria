<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# ADR-0012: Key-provider abstraction — `tpm` | `file`

**Status:** accepted
**Date:** 18/08/2026

## Context
Three features need device-held signing keys: evidence anchors (T9b, v0.2), device
identity (security-architecture), and entitlement binding (v0.5). The TPM that is
supposed to hold those keys arrives with the CM5 carrier board at v1.0 — the Pi 5
development platform has none, and the CM5 has none without the carrier (ADR-0007,
ADR-0008). As scheduled, every TPM-dependent feature would land two to three
milestones before any TPM exists on any hardware the project owns (AUDIT-001 C8).

The evidence store already handles an analogous problem honestly: a record whose
time source was degraded says so (`docs/evidence-store.md`). Key provenance needs
exactly the same treatment, or v0.2–v0.5 evidence bundles will imply hardware-backed
trust they do not have (AUDIT-001 D3).

Decided by the founder in session 001 (the internal operations log, answer 1).

## Decision
A key-provider abstraction with two provider classes:

- **`tpm`** — keys generated and held in a TPM 2.0 / secure element, never exported.
  The production path on the CM5 carrier; also exercisable on development hardware
  via an SPI TPM hat (Infineon SLB9670/9672-class on GPIO SPI, `tpm_tis_spi`),
  supported **from v0.2** so the real path is tested early and informs the carrier
  TPM part selection (ADR-0008 requirement 1).
- **`file`** — keys on the encrypted data partition. The default, friction-free
  development path. Explicitly development-grade.

Every artifact a provider signs — evidence anchors, device identity, entitlement
bindings — records the provider class that signed it. File-signed artifacts are
labelled development-grade in the evidence chain and in every export; verification
tooling surfaces the label rather than burying it. The provider is selected by
configuration/machine, never silently.

The provider field enters the v0.1 schemas (T4b): the anchor record, the device
identity, and the entitlement shape all carry it. This is why the decision precedes
the schema freeze.

## Consequences
- T9b and the v0.5 entitlement work are unblocked on hardware that exists today;
  switching a device to `tpm` at v1.0 (T25) is a configuration change, and the chain
  records the upgrade point honestly.
- Evidence bundles can never masquerade as hardware-backed: an auditor sees the
  provider class per anchor. This is a feature, not a caveat — overclaiming here
  would be the real defect.
- One or two SPI TPM hats are purchased for the Pi 5 dev units so the `tpm` path is
  continuously exercised from v0.2, not first debugged on carrier revision A.
- The abstraction is one more interface to maintain, and the `file` path must be
  implemented with the same care as the `tpm` path (permissions, key generation at
  first boot, no keys in images — RULES.md rule 2 applies to both).

## Alternatives considered
- **Wait for the TPM (v1.0)** — blocks the evidence store and entitlements for
  multiple milestones and leaves v0.2–v0.5 without the project's highest-value
  output. Rejected.
- **Software TPM emulation (swtpm)** — would let the code path claim `tpm` while
  the trust is software-grade, which is precisely the dishonest labelling this ADR
  exists to prevent. Rejected.
- **Mandatory TPM hat on all development hardware** — cost and friction for every
  contributor, and a hat is still not the carrier's TPM part, so the labelling
  problem remains. Kept as an optional path instead.
