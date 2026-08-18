<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# Evidence store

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

## Disk exhaustion — decision pending (AUDIT-001 G4)
Refusing export reclaims zero bytes, so an append-only chain on finite storage needs a
defined behaviour when the disk fills. The candidates are **chain compaction** (retain
record hashes and anchors, drop payloads past retention — the chain stays verifiable)
or a **hard failure mode** (stop recording, raise a security event; decide whether
capture continues). This must be decided before T4b freezes the record schema, because
compaction requires the schema to represent payload-elided records. "Disk full" on an
evidence store is a security event either way, and its behaviour is chosen
deliberately, not discovered.
