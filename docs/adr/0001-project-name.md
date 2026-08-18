<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# ADR-0001: Project name — Phryktoria

**Status:** accepted
**Date:** 17/08/2026

## Context
The name must work as a brand, a Yocto layer name, a CLI binary and a product mark,
and must survive a Class 9 / Class 42 trademark clearance in the EU. Earlier
candidates (Phylax, Ephor) were rejected after namespace checks found multiple
existing security companies and packages.

## Decision
The project and product are named **Phryktoria** — the ancient Greek beacon-relay
network of mountaintop towers, each visible to the next, passing a warning across
distance.

The **PH + K** spelling is canonical. The `phryctoria` (PH+C) spelling is used by two
small academic repositories and an IBM Research paper; `fryktoria` (F+K) is used by a
Greek telecom/IT consultancy. The PH+K spelling is unclaimed.

## Consequences
- CLI binary is `phry`; layers are `meta-phryktoria-*`; hardware SKUs are short (PK-1).
- All four spellings must be registered as domains and redirected to the canonical one.
- `phryktoria` must be reserved on GitHub, crates.io and PyPI immediately.
- Trademark clearance in Classes 9 and 42 is required before public announcement, and
  must specifically address the phonetic similarity to `fryktoria.com`.
- Three ambiguous letters (PH/F, C/K, Y) are a permanent usability cost, mitigated by
  redirects and the short CLI name.

## Alternatives considered
Pyrsos (clean, but names the single flame rather than the network), Vardia,
Katoptron, Limes, Specula, Phylax (rejected — four existing security companies plus a
crates.io package in the same category).
