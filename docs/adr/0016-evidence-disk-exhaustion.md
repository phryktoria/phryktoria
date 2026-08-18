<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# ADR-0016: Evidence store behaviour on disk exhaustion — chain compaction

**Status:** accepted
**Date:** 18/08/2026

## Context
The evidence store is append-only and retention "expiry" only refuses export — it
reclaims zero bytes (AUDIT-001 G4). On finite storage the design must state what
happens when the disk fills; "disk full" on an evidence store is a security event
whose behaviour must be chosen deliberately, not discovered in the field. The
choice affects the v0.1 record schema (T4b): compaction requires the chain format
to represent payload-elided records.

Decided by the founder on 2026-08-18.

## Decision
**Chain compaction.** When the evidence volume reaches a configured high-water
mark, records past their retention period are compacted: the payload is dropped,
the record's `seq`, `prev_hash`, `hash`, `kind`, `timestamp` and `tenant_id` are
retained, and the chain therefore remains verifiable end-to-end. Anchors are never
dropped.

- Compaction is itself recorded: a `kind = health` (or dedicated `compaction`)
  record states the affected sequence range and the reason. A verifier sees
  *that* compaction happened, *when*, and that the chain still holds — a gap is
  visible, never silent.
- Records within their retention period are never compacted. If the disk fills
  with only in-retention records, the store stops accepting new records, raises a
  persistent security event (dashboard + health), and capture continues — losing
  observation because the audit trail is full would trade a security function for
  a bookkeeping one.
- The record schema (T4b) must represent a payload-elided record such that its
  original `hash` remains checkable against the chain.

## Consequences
- The strongest claim — "verification with no Phryktoria software" — survives
  compaction: hashes and anchors are retained; only elided payload content
  becomes unrecoverable, and that only after its retention period.
- T4b gains a schema requirement (payload-elided record representation) and T9b
  gains implementation criteria (high-water mark, compaction record, the
  in-retention full-disk stop behaviour).
- Operators sizing storage generously never see compaction; the 400-day default
  retention on the reference NVMe remains realistic per AUDIT-001 G4's estimate.

## Alternatives considered
- **Hard failure (stop recording)** as the primary mode — preserves every byte but
  turns a full disk into an indefinite evidence outage requiring operator
  intervention; kept only as the fallback for the in-retention-records-only case,
  where compaction is forbidden by definition.
- **Hard failure + stop capture** — maximal audit integrity, but makes a full
  disk a denial-of-service against the device's primary function. Rejected.
- **Silent rotation/deletion** — indistinguishable from tampering in an
  append-only design. Rejected outright.
