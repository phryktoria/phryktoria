<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# Licensing

Phryktoria is open core and licensed per component. Every file carries an SPDX
identifier; the authoritative mapping is:

| Path | Licence | Rationale |
|---|---|---|
| `layers/**` | `MIT` | Yocto community norm; recipes carry no moat and reuse is the point |
| `components/**` | `AGPL-3.0-only` | Our application code; the network clause protects the commercial model |
| `docs/**`, root `*.md`, `website/**` pages and docs | `CC-BY-4.0` | Frictionless reuse |
| `kas/**`, `tools/**` | `MIT` | Build tooling |
| `schemas/**` | `MIT` | Interface definitions; third-party tooling must be able to embed them (ADR-0017) |
| `.github/**`, repo dotfiles, website CSS/JS and plumbing | `MIT` | Tooling and config |
| `website/public/assets/img/**` (brand images) | `LicenseRef-Outis-Labs-Brand` | Trademark artwork is all rights reserved — the software licence grants no trademark rights (ADR-0015, `GOVERNANCE.md`) |

Full licence texts are in `LICENSES/` (REUSE-compatible layout).

## Third-party components

The built image includes software under other licences, including GPL-2.0 (Suricata),
BSD-3-Clause (Zeek) and others. The complete list, with versions and licences, is
generated as an SBOM for every release. Source for GPL components is published with
each release in accordance with those licences.

**Boundary rule:** our AGPL components communicate with GPL components over IPC and
never link against them. Do not vendor GPL code into `components/`.

## Commercial licensing

Contributions are accepted under the CLA in `CLA.md`, which allows Outis Labs
to offer commercially licensed builds to organisations that cannot accept AGPL terms.
The scope of what remains permanently open is stated in `GOVERNANCE.md` and will not
be narrowed retroactively.
