<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# ADR-0003: Yocto release and build tooling

**Status:** accepted
**Date:** 17/08/2026

## Context
A commercial appliance needs a long support window and predictable maintenance. Yocto
5.3 (Whinlatter) is already end of life; Yocto 6.0 (wrynose) is the current LTS and is
supported to April 2030. `meta-raspberrypi` provides a `raspberrypi5` machine and a
wrynose branch.

## Decision
Target Yocto **6.0 wrynose LTS**. All builds go through **kas** with every layer pinned
to an explicit SHA. No `master`, no floating branches.

## Consequences
- A declared CRA support period longer than the LTS window forces a mid-life LTS
  migration; this must be planned into the roadmap rather than discovered.
- Reproducible builds are achievable from day one.
- Contributors must install kas; raw `bitbake` setup instructions are not supported.

## Alternatives considered
Scarthgap (older LTS, shorter remaining window); rolling release (unacceptable for a
product); Buildroot (faster to start, weaker licence-compliance and CVE tooling).
