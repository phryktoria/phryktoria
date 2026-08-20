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

## Amendment (2026-08-20): wrynose is not shipped through poky

Verified at T2 pinning time against the upstream remotes: the combined `poky`
repository has **no `wrynose` branch** (nor `whinlatter`); its release branches
end at `walnascar`. The release is published only through the split
repositories, all of which carry `wrynose` (or the paired version branch):

| Repository | Branch | Provides |
|---|---|---|
| `openembedded-core` | `wrynose` | `meta`, `oe-init-build-env` (`LAYERSERIES_CORENAMES = "wrynose"`) |
| `bitbake` | `2.18` | bitbake (oe-core wrynose declares `BB_MIN_VERSION = "2.18.0"`) |
| `meta-yocto` | `wrynose` | `meta-poky` (the poky reference distro, used only by the T2 bring-up manifest) |

The decision is unchanged — Yocto 6.0 wrynose LTS, everything pinned to SHAs —
but the mechanism is: `kas/` pins `openembedded-core`, `bitbake` and (while the
bring-up manifest exists) `meta-yocto` individually. bitbake is checked out at
`openembedded-core/bitbake`, the layout `oe-init-build-env` expects. The other
layers (`meta-openembedded`, `meta-security`, `meta-raspberrypi`, `meta-rauc`)
all have `wrynose` branches as originally assumed.

Consequence recorded, not decided here: `meta-rauc-community` (the usual home of
`meta-rauc-raspberrypi`, AUDIT G9) has no `wrynose` branch — newest is
`scarthgap`. The G9 decision (pin it anyway, or write tryboot glue in our BSP)
remains open for T8.
