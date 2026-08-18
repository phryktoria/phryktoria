<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# Contributing

Thank you for considering a contribution.

## Before you start

- Read `ARCHITECTURE.md` and the ADRs in `docs/adr/`.
- Open an issue before large changes. Scope discipline matters here more than throughput.
- Security issues do **not** go in public issues — see `SECURITY.md`.

## Legal requirements

Two things are required, and both are automated:

1. **DCO sign-off** on every commit: `git commit -s`.
2. **CLA** — a one-time agreement, see `CLA.md`. This is what allows the project to
   offer commercial licences; without it we cannot accept your patch.

## Commit and PR conventions

- Conventional Commits: `feat(responder): add nftables backend`.
- One concern per commit; rebase rather than merge.
- Every PR must state a **Security impact** section, even if it is "none".
- Structural changes require an ADR in the same PR.

## Code requirements

- SPDX header on every new file, matching the licence map in `LICENSE.md`.
- Builds must pass `kas build kas/phryktoria-rpi5-dev.yml`.
- `yocto-check-layer` must stay clean for all three layers.
- No new `cve-check` regressions.
- No pinning to a branch; pin revisions in `kas/`.

## Local development

See `docs/build.md`. Minimum: a Linux host, 8 CPU threads, 32 GB RAM recommended,
and roughly 100 GB of free disk for the first build.
