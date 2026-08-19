<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: MIT -->

# Data-model schemas

**These files are normative** (ADR-0017). The tables in `docs/*-schema.md` are
explanatory; on any disagreement the schema wins and the doc gets fixed.

## Layout

```
schemas/v1/
├── alert.schema.json             the normalised alert bus shape (ADR-0013)
├── asset.schema.json             passive asset inventory record (ADR-0011)
├── evidence-record.schema.json   hash-chained evidence record (ADR-0011/0016)
├── evidence-anchor.schema.json   signed chain anchor, key provider recorded (ADR-0012)
├── pack-manifest.schema.json     domain pack manifest, detached signature (ADR-0010/0018)
├── entitlement.schema.json       device-bound pack entitlement (ADR-0010/0012)
├── update-bundle.schema.json     update-transport bundle manifest — DRAFT, see below
└── examples/                     worked examples; every *.example.json must
    └── invalid/                  validate, every *.invalid.json must be rejected
```

All schemas are JSON Schema draft 2020-12 with `additionalProperties: false` —
unknown keys are an error, not a warning, matching the config philosophy.

## Versioning and migration policy

- Every document carries an integer `schema_version`; every schema pins it with
  `const`.
- **v1 freezes when the founder approves the shapes at task T4b.** After the
  freeze, *any* change to a schema — additive included, because unknown keys
  are rejected — is a new `schema_version` and a new `schemas/v<N>/` directory.
  Old directories are never edited or deleted.
- Every version bump ships with a migration note in `schemas/MIGRATIONS.md`
  (created on first bump) stating what changed, why, and how a consumer
  translates old documents forward. A bump without a migration note does not
  merge.
- Consumers declare the versions they accept and must reject documents whose
  `schema_version` they do not know — never guess.
- Fixing a typo in a `description` (no validation change) is not a version
  bump; CI's example validation is the arbiter of "no validation change".

**Exception — `update-bundle.schema.json` is a DRAFT.** It is the
update-transport abstraction's bundle shape (decided-now item; the transport
must exist before the first thing that would otherwise hard-code network
fetching). It may change *without* a version bump until its first consumer
lands (rule updates, task T6), at which point it freezes under the rules above.
No other v1 schema has this status.

## Signing and hashing

RFC 8785 canonical JSON, SHA-256 digests, detached signatures — see ADR-0018.
Pack and bundle manifests deliberately contain no signature field; anchors and
entitlements carry theirs internally, covering the document minus the
`signature` member.

## Validation

```
python3 tools/validate-schemas.py
```

Checks every schema against the 2020-12 metaschema, every
`examples/*.example.json` against its schema (matched by filename prefix), and
every `examples/invalid/*.invalid.json` for the *expected* rejection. CI runs
this on every push and PR (`.github/workflows/schemas.yml`); the check is
required on `main`.
