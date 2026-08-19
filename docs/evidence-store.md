<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# Evidence store

> **Normative schemas:** `schemas/v1/evidence-record.schema.json` and `schemas/v1/evidence-anchor.schema.json` (ADR-0017). This document is explanatory; on disagreement the schemas win.

Append-only, hash-chained, time-anchored records. Implemented by `phry-evidence`.

## What gets recorded
Findings promoted from the alert bus; every configuration change with before/after;
every responder action and its expiry; firmware, rule, model and pack updates;
entitlement state changes; capture-loss events and service health transitions.

## Record shape (draft)

| Field | Notes |
|---|---|
| `seq` | Monotonic, gapless |
| `prev_hash` | Commits to the previous record; the chain |
| `timestamp` | RTC-backed; GNSS where fitted; source recorded explicitly |
| `tenant_id` | Present from v0.1 even with one tenant |
| `kind` | finding \| config \| action \| update \| entitlement \| health |
| `subject` | Asset reference, flow reference, or component name |
| `payload` | Kind-specific, schema-validated |
| `pack` | Which domain pack produced it, if any |
| `hash` | Digest of this record |

Anchors are written periodically: a signed statement over the chain head, using the
configured key provider (ADR-0012). Each anchor records the provider class: `tpm` on
product hardware, `file` on TPM-less development hardware. File-signed anchors are
development-grade, and exports say so — the same honesty the store already applies to
degraded time sources.

## Verification
An exported bundle contains records, chain, anchors and the public key. Verification must
be possible on a third party's machine using a documented open procedure and no Phryktoria
software. If an auditor cannot check it independently, it is not evidence.

## Time
Trustworthy time is a hardware dependency: the carrier carries a battery-backed RTC, and
GNSS as optional fit (ADR-0008). Network time is a hint that is recorded as such, never the
sole source. A record whose time source was degraded says so.

## Retention
Expiry refuses export of aged records and writes the expiry to the chain. Nothing is
silently deleted, and gaps are always visible.

## Disk exhaustion — chain compaction (ADR-0016)
Refusing export reclaims zero bytes, so the behaviour when the disk fills is defined:
at a configured high-water mark, records past retention are **compacted** — payloads
dropped, hashes and anchors retained, chain still verifiable — and the compaction is
itself recorded with the affected sequence range. In-retention records are never
compacted; if the disk fills with only those, the store stops accepting records and
raises a persistent security event while capture continues. The record schema (T4b)
must represent payload-elided records. Decided 2026-08-18; details and alternatives
in ADR-0016.
