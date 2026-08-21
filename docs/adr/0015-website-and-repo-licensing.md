<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# ADR-0015: Licence map completion — website, brand assets, repo plumbing

**Status:** accepted
**Date:** 18/08/2026

## Context
The licence map in `RULES.md`/`LICENSE.md` covered `layers`, `components`,
`docs`, `kas` and `tools` — but not `website/**`, the root-level documents, or
repository plumbing like `.github/**` (AUDIT-001 G7/W1). T1's REUSE lint requires
every file to carry an SPDX identifier, which forces the decision. The dangerous
default would have been MIT for everything under `website/`: `mark.svg` is the
company logo, and MIT-licensing the trademark artwork undercuts the "licence
grants no trademark rights" position in `GOVERNANCE.md` and the imprint.

Confirmed by the founder on 2026-08-18 (per the audit's recommendation).

## Decision
The licence map gains these rows:

| Path | Licence |
|---|---|
| Root `*.md` (README, GOVERNANCE, ROADMAP, SECURITY, …) | `CC-BY-4.0` |
| `website/**` pages and documentation (HTML, README, DEPLOY) | `CC-BY-4.0` |
| `website/public/assets/css/**`, `assets/js/**` | `MIT` (unchanged) |
| Website plumbing: `.htaccess`, `robots.txt`, `sitemap.xml`, `security.txt` | `MIT` |
| `.github/**`, repo dotfiles (`.gitignore`, `.editorconfig`) | `MIT` |
| Brand images: `website/public/assets/img/**` | `LicenseRef-Outis-Labs-Brand` — all rights reserved |

`LICENSES/LicenseRef-Outis-Labs-Brand.txt` states the brand terms: unmodified
referential use is permitted; use as the branding of any product, fork or
distribution is not. Forks may use the code, not the name or the marks.

## Consequences
- REUSE lint can pass with every file mapped; the licence-map ambiguity is gone.
- The logo cannot be reused under an open licence by mistake; the trademark
  position in `GOVERNANCE.md` stays coherent. A fuller trademark usage policy is
  still due before v1.0 (`GOVERNANCE.md`), and the brand licence points at it.
- One non-OSI LicenseRef exists in an otherwise open repository — the exception
  is deliberate, narrow (images only), and documented here and in the map.
- Page *content* under CC-BY-4.0 may be quoted and reused with attribution,
  which is wanted for documentation-adjacent marketing text.

## Alternatives considered
- **Everything MIT** — simplest, but open-licenses the trademark artwork;
  rejected (the audit's core objection).
- **Everything CC-BY-4.0** — still grants reuse rights over the brand artwork
  and is an odd licence for CSS/JS; rejected.
- **CC0 for plumbing files** — a fourth licence in the tree for negligible
  benefit over MIT; rejected to keep the licence count low.

## Amendment — 2026-08-21: the website left this repository

The outislabs.com site is now developed in a dedicated repository; `website/**`
was removed from this one, and product-site content will not return here. The
decisions above are unchanged in substance and travel with the files:

- The `website/**` and brand-image rows leave the licence map because the paths
  no longer exist, not because the licensing changed.
- `LICENSES/LicenseRef-Outis-Labs-Brand.txt` moved out with the brand artwork
  (REUSE lint fails on a licence no file uses). The brand terms it stated —
  unmodified referential use permitted, use as the branding of any product,
  fork or distribution not — now apply from the website repository.
- The trademark position stands: brand artwork is all rights reserved, and no
  licence in this repository grants trademark rights (`GOVERNANCE.md`; the
  licence maps keep a note saying so).
