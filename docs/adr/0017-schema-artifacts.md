<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# ADR-0017: Machine-readable schemas — location, licence, normative status

**Status:** accepted
**Date:** 19/08/2026

## Context
T4b turns the schema drafts in `docs/` into versioned JSON Schemas that every
component writes against. Three questions must be settled before the first
schema file lands: where they live, under what licence, and which artifact wins
when a doc and a schema disagree.

## Decision
- **Location:** `schemas/v<N>/*.schema.json` (JSON Schema draft 2020-12), with
  worked examples in `schemas/v<N>/examples/`. Versioning and migration policy
  in `schemas/README.md`.
- **Licence: MIT.** Schemas are interface definitions; third parties must be
  able to embed them in their own tooling (verifiers, exporters, SIEM
  integrations) without AGPL questions — reuse is the point, exactly as for the
  Yocto layers. The licence map in `RULES.md`/`LICENSE.md` gains a
  `schemas/**` → MIT row in the same change. JSON cannot carry comment
  headers, so SPDX information for `schemas/**/*.json` is supplied by a
  `REUSE.toml` annotation instead of per-file headers.
- **Normative status:** the schema files are **normative**; the tables in
  `docs/*-schema.md` are explanatory. On any disagreement the schema wins and
  the doc gets fixed. Each schema doc carries a pointer to its normative
  schema.
- Every worked example validates against its schema in CI; a change that
  breaks an example is caught before merge.

## Consequences
- Components and third-party tools consume one unambiguous artifact.
- The drift class found by AUDIT-001 (C1/C2-style divergence between prose
  documents) cannot silently affect the data model: CI validates examples, and
  the normative-wins rule resolves conflicts mechanically.
- One more top-level directory and licence-map row to maintain.

## Alternatives considered
- **Schemas under `docs/`** (CC-BY-4.0) — a licence meant for prose applied to
  interface artifacts, and attribution obligations for embedding a schema in a
  verifier. Rejected.
- **AGPL like `components/**`** — would deter third-party verification tooling,
  the opposite of the evidence store's "verifiable with no Phryktoria
  software" goal. Rejected.
- **Docs stay normative, schemas generated** — generation machinery before any
  component exists; and prose is a poor source of truth for validators.
  Rejected.
