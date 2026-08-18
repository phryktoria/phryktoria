<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# SBOM and licence compliance

## Generation
SPDX SBOMs are produced by the Yocto `create-spdx` tooling for every image build and
published as a release artifact. CI fails if SBOM generation fails.

## Vulnerability tracking
`cve-check` runs on every build against the current NVD data. New CVEs above the agreed
severity threshold block a release until triaged. Triage outcomes are recorded, including
"not affected" with a reason.

## Source distribution
The image includes GPL-licensed components. Complete corresponding source for those
components is published with every release. `ARCHIVER` is configured to produce source
archives as part of the release build.

## Boundary rule
Our AGPL components never link against GPL components; communication is over IPC. Do not
vendor GPL code into `components/`. This boundary is what preserves the commercial
licensing option and must be checked in review.
