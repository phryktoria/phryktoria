<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# Release process

## Cadence
- Monthly rebuild of the current release branch, regardless of whether code changed —
  upstream CVE fixes land continuously.
- Feature releases when a milestone in `ROADMAP.md` completes.
- Security releases as needed, on the timeline in `SECURITY.md`.

## Checklist

1. `cve-check` clean or every finding triaged with a recorded reason.
2. SBOM generated (SPDX) and attached to the release.
3. Source archives for GPL components published.
4. `yocto-check-layer` clean for all three layers.
5. Image tests pass in QEMU and on `raspberrypi5` hardware.
6. `CHANGELOG.md` updated; security fixes listed with severity.
7. Bundle signed **manually**, with the production key, outside CI.
8. Anti-rollback counter incremented if the release fixes a security issue.
9. Tag `vX.Y.Z`, signed.

## Support windows
- Current release and previous minor receive security updates.
- The commercial appliance carries a separately declared support period (CRA
  requirement) — see `docs/compliance/cra.md`.

## What CI must never do
Hold production signing keys, sign a production bundle, or publish a release
automatically. The signing step is manual and audited, deliberately.
