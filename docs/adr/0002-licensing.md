<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# ADR-0002: Open-core licensing and CLA

**Status:** accepted
**Date:** 17/08/2026

## Context
The project must be trusted and widely adopted as open source, while remaining the
basis of a commercial appliance. A single permissive licence would let a competitor
ship a closed derivative on the same hardware; a proprietary "source available"
licence would forfeit the trust the open project exists to build.

## Decision
Licence per component: `MIT` for Yocto metadata, `AGPL-3.0-only` for application code
in `components/`, `CC-BY-4.0` for documentation. Contributions require both DCO
sign-off and a CLA granting relicensing rights.

Our AGPL code communicates with GPL components (Suricata) over IPC and never links
against them.

## Consequences
- Commercial licences can be offered to organisations that cannot accept AGPL.
- The CLA must be in place **before** the first external contribution; it cannot be
  applied retroactively.
- Some contributors will decline the CLA. Accepted cost.
- The permanently-open scope in `GOVERNANCE.md` is a public commitment made before the
  project has leverage, and must not be narrowed later.

## Alternatives considered
Apache-2.0 + DCO (maximum adoption, no protection against a closed competitor
appliance); BSL or SSPL (rejected — reads as a pre-announced rug-pull and destroys the
trust the open project is for).
