<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# ADR-0013: Alert-bus ownership and fan-out

**Status:** accepted
**Date:** 18/08/2026

## Context
The architecture's central element — the "normalised alert bus" — had no owning
component (AUDIT-001 G1). It has at least four consumers with different needs:
the dashboard (display + SQLite persistence), the responder (must act promptly),
the inventory (context enrichment), and the evidence store (findings promoted to
audit records). The transport is a local Unix socket carrying length-prefixed,
schema-versioned JSON (`docs/alert-schema.md`). Fan-out to independent consumers
with backpressure is a real piece of software with a name, a memory budget and a
failure mode — leaving it unowned means T7 would invent it under deadline.

`docs/alert-schema.md` originally specified a *global* drop-lowest-severity policy;
across independent consumers that is needless complexity — a slow inventory must
not cost the responder an alert.

Decided by the founder in session 001 (the internal operations log): per AUDIT
G1's recommendation, with the owner choice argued here.

## Decision
A small, dedicated bus daemon, **`phry-busd`**, owns the bus. It is core
infrastructure: AGPL-3.0-only and on the permanently-open list in `GOVERNANCE.md`.

- Detector adapters (Suricata, Zeek, phry-infer, Slips) **publish** to the daemon's
  socket; consumers **subscribe** on connect.
- Each consumer gets a **bounded queue**, sized per consumer. When a consumer's
  queue is full, the lowest-severity alerts *in that consumer's queue* are dropped
  first. Every drop increments a **per-consumer drop counter**; counters are exposed
  as health data, visible in the dashboard, and health transitions reach the
  evidence store. Dropping silently is a bug.
- A slow or dead consumer never delays or drops delivery to the others, and never
  blocks a publisher.
- Wire format is the schema-versioned alert schema; the daemon validates framing,
  not semantics. It holds queues in memory only — persistence is the dashboard's
  job (SQLite), audit persistence is the evidence store's job. Memory budget:
  small, fixed, enforced (bounded queues are the mechanism).

**Why a dedicated daemon and not a subcomponent of the dashboard** (the other
candidate in AUDIT G1): the dashboard is the device's largest attack surface — the
web UI — and the threat model demands the responder be isolated from it (AUDIT-001
S5). Routing the enforcement path's input *through* the dashboard process would
couple the responder's and evidence store's availability to the process most likely
to be restarted, upgraded, or compromised. A dashboard crash must cost the operator
a screen, not the audit trail. A single-purpose daemon with no parsing of untrusted
web input is also the component easiest to harden (systemd sandboxing, tiny code
surface) and to reason about under memory pressure.

## Consequences
- One more daemon in the minimal image. The cost is accepted deliberately: it is
  purpose-built, small, and replaces N×M ad-hoc socket wiring between detectors and
  consumers. (RULES.md's "new runtime dependency" caution is satisfied — the
  founder approved a named bus owner in session 001.)
- `docs/alert-schema.md`'s transport section is amended to per-consumer bounded
  queues with drop counters (done in the same change as this ADR).
- T7 implements the daemon alongside the Suricata adapter and dashboard;
  `RULES.md`'s repository map and the components tree gain `phry-busd` when the
  component is created.
- The bus wire format is schema-versioned from day one; the daemon is deliberately
  too dumb to need coordinated upgrades with its consumers.

## Alternatives considered
- **Bus as a dashboard subcomponent** — rejected above: couples enforcement and
  evidence to the attack-surface process; violates the isolation posture.
- **Per-consumer sockets written directly by each detector adapter** — N×M
  connections, backpressure reimplemented in every adapter, no single place for
  drop accounting. Rejected.
- **One consumer persists, others tail the store** — serialises everything through
  SQLite, gives the responder disk-latency alert delivery, and makes the dashboard
  load-bearing again. Rejected.
- **An existing broker (MQTT/Redis/nanomsg)** — a third-party runtime dependency
  with its own memory profile, CVE stream and configuration surface on a tightly
  budgeted minimal image, to get a fraction of features used. Rejected; the needed
  daemon is a few hundred lines with a stable spec.
- **Global drop-lowest-severity (the original wording)** — cross-consumer
  coordination for no benefit; a slow consumer should pay its own cost. Relaxed to
  per-consumer.
