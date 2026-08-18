<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# Roadmap

Scope discipline is the primary risk to this project. Anything not listed here is
out of scope until it is added here by an ADR.

## v0.1 — It boots and it sees
- Yocto `wrynose` LTS, `raspberrypi5` machine, kas manifests pinned
- Read-only rootfs + dm-verity, signed boot with **development** keys
- `mirror` capture mode only
- Suricata from `meta-security`, EVE JSON to local store
- `phry-configd` with schema-validated config
- Minimal dashboard: alert list, interface status, health — TLS + mandatory auth
- RAUC A/B updates (dev keys)
- CI: build, `yocto-check-layer`, SPDX/SBOM, `cve-check`
- **Schemas only, no implementation:** asset inventory data model, structured finding
  metadata, hash-chained evidence store, pack manifest, entitlement shape,
  multi-tenancy keys, update transport abstraction
  (see `docs/business/product-strategy.md` §5)

v0.1 is released as soon as this list is complete (after T8 in `docs/first-tasks.md`
numbering). Do not hold the release for v0.2 work — shipping something real early
matters more than feature completeness.

## v0.2 — Context and the response contract
- Zeek recipe (ours to maintain)
- Alert bus normalisation across Suricata + Zeek
- `phry-responder` with `null` and `local-nft` backends
- Audit log, TTL expiry, allowlist, circuit breaker
- `phry-evidence`: hash chain, signed anchors (key provider per ADR-0012), verifiable export
- Dashboard: search, retention policy, user management (auth itself is mandatory from v0.1)

## v0.3 — Inline and real prevention
- Dissector plugin interface (Zeek/Spicy); signed pack loading; generic IT domain
  pack skeleton (manifest schema exists from v0.1)
- Passive asset inventory populated from Zeek; passive CVE correlation
- `bridge` mode with confirm-or-revert
- `suricata-inline` backend
- `firewall-api` backend (OPNsense first)
- Published throughput benchmarks, honestly measured

## v0.4 — The ML detector
- `phry-infer` service, ONNX runtime, Zeek feature extractor
- Explainable output: feature attributions in the alert schema
- Visible baseline learning period with an honest cold start
- Separate training repository, versioned and signed models
- On-site baseline learning period; documented evaluation limits

## v0.5 — Commercial machinery
- Entitlement system bound to device identity via the key-provider abstraction
  (ADR-0012; TPM on product hardware), verified offline
- Compliance evidence *engine* and the first report template (reporting over the
  evidence store implemented in v0.2)
- Entitlement enforcement and commercial pack verification (the pack format and
  signing scheme exist from v0.1/v0.3)

## v1.0 — Product-grade
- `switch-port` backend
- Slips as optional container in `full` image
- CM5 machine config, TPM-backed identity, LUKS data partition
- Production signing infrastructure, anti-rollback
- CRA technical documentation pack, declared support period
- Maritime domain pack; rugged hardware tier; zero-touch commissioning

## v1.x
- Fleet learning without data egress; industrial OT pack; MSP multi-tenancy surfaced

## Explicitly out of scope
- Gateway/router mode (revisit only if two real deployments need it)
- Cloud multi-tenant SIEM
- Windows/macOS agents
- Wireless capture (device ships without radios by design)
- Endpoint agents
- Full packet capture as a headline feature (storage economics fail on this hardware)
- Active scanning of OT networks — passive-only is a selling point, not a limitation
- A consumer product, or any third hardware tier
