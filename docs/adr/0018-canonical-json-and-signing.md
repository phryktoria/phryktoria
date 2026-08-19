<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# ADR-0018: Canonical JSON and detached signatures for signed artifacts

**Status:** accepted
**Date:** 19/08/2026

## Context
Four artifact families are signed or hash-chained JSON: evidence records and
anchors (ADR-0011/0016), pack manifests (ADR-0010), entitlements, and update
bundles. Signing JSON requires a byte-exact canonical form, and the
domain-packs draft had a design flaw flagged at T0.1: a `signature` field
*inside* `manifest.json` covering only the content digest leaves `name`,
`version` and `requires` unprotected.

## Decision
- **Canonicalisation: RFC 8785 (JSON Canonicalization Scheme, JCS).** Every
  hash or signature over a JSON document is computed over its JCS form,
  UTF-8 encoded. This applies to evidence record hashes, anchor statements,
  pack manifests, entitlements and update-bundle manifests.
- **Detached signatures.** Signed documents never contain their own
  signature. A pack ships `manifest.json` + `manifest.sig`; an update bundle
  ships `bundle.json` + `bundle.sig`. The signature covers the JCS form of the
  *entire* manifest — which includes the per-file `digests` map — so name,
  version, dependency constraints and all content are protected. (Evidence
  anchors and entitlements are themselves statements *about* other data, so
  their `signature` field covers the JCS form of the document minus the
  `signature` member — the one exception, and the schema says so.)
- **Algorithms.** Pack manifests, update bundles and entitlements:
  **Ed25519**. Evidence anchors: algorithm follows the key provider
  (ADR-0012) — `ecdsa-p256-sha256` on TPM-held keys (universal TPM 2.0
  support), `ed25519` on file-backed keys. The algorithm identifier is
  recorded in every signature structure, so future migration is a new
  identifier, not a format break.
- **Hashes** are SHA-256, lowercase hex, everywhere a digest appears.

## Consequences
- Independent verification needs only off-the-shelf primitives: JCS, SHA-256,
  Ed25519/ECDSA — satisfying "verifiable with no Phryktoria software"
  (ADR-0011).
- The unprotected-manifest-fields flaw is closed at the format level; T13
  verifies the implementation against it.
- JCS forbids nothing the schemas emit (no floats with exotic
  representations are used in signed documents; integers and strings only).
- Every signer/verifier must carry a JCS implementation — small, widely
  available, and testable against RFC 8785 vectors.

## Alternatives considered
- **Signature inside the manifest** — the flaw this ADR exists to fix.
- **JWS/COSE envelopes** — heavier dependency surface and worse
  human-inspectability for air-gapped audits; nothing needed beyond detached
  signatures. Rejected for v1, not precluded later (new algorithm/container
  identifiers).
- **Canonicalise-by-convention ("don't reformat the file")** — byte-fragility
  disguised as simplicity; any tooling that round-trips JSON breaks it.
  Rejected.
