<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# ADR-0006: Detection stack and the ML path

**Status:** accepted
**Date:** 17/08/2026

## Context
Signature detection alone misses unknown attacks; behavioural metadata alone does not
enforce. "Well-known open source AI detectors" is a thin field: Slips is the credible
name but is a Python + Redis stack, which is a permanent maintenance tax on an LTS
branch.

## Decision
- **Suricata** — signatures and, in bridge mode, enforcement. Use the existing
  `meta-security` recipe rather than writing our own.
- **Zeek** — connection and protocol metadata. We own this recipe; there is no upstream
  Yocto recipe we would trust.
- **phry-infer** — first-class native ONNX/tflite anomaly detection over Zeek
  connection features. One recipe, bounded memory, no Python at runtime.
- **Slips** — optional, as an OCI container in the `full` image only.

All detectors emit one normalised alert schema onto a shared bus.

## Consequences
- The Zeek recipe is a standing maintenance commitment; budget it in every LTS bump.
- Model provenance requires a separate training repository with versioned, signed
  artifacts.
- Published evaluation must state honestly that public IDS datasets do not transfer to
  a real LAN, and that an on-site baseline learning period is required.
- Memory budget: 16 GB is recommended for the full stack; 8 GB is the floor.

## Alternatives considered
Native Slips packaging (dozens of recipes, breaks on every Python bump); Suricata only
(no behavioural context, no ML); cloud-side inference (defeats a LAN-local appliance).
