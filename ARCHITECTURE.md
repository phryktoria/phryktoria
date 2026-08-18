<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# Architecture

## Overview

```
        ┌─────────── capture ───────────┐
        │  mirror port  |  inline bridge│
        └───────────────┬───────────────┘
                        │ AF_PACKET
        ┌───────────────▼───────────────┐
        │  Suricata        Zeek         │   detection
        │  (signatures)    (metadata)   │
        └───────┬───────────────┬───────┘
                │ EVE JSON      │ logs
                │        ┌──────▼──────┐
                │        │ phry-infer  │   ML detectors (ONNX/tflite)
                │        └──────┬──────┘   (+ optional Slips container)
                │               │
        ┌───────▼───────────────▼───────┐
        │      normalised alert bus     │   one schema for all detectors
        └──┬──────────┬──────────┬──────┘
           │          │          │
  ┌────────▼──┐  ┌────▼───────┐  └──────────┐
  │phry-      │  │phry-       │             │
  │inventory  │  │evidence    │             │
  │(assets +  │  │(hash-chain │             │
  │ CVE corr.)│  │ + anchors) │             │
  └────────┬──┘  └────┬───────┘             │
           │          │                     │
     ┌─────▼──────────▼────┐  ┌─────────────▼────┐
     │   phry-dashboard    │  │  phry-responder  │
     │   (LAN web UI/API)  │  │  (policy engine) │
     └─────────────────────┘  └───┬──────────────┘
                                  │ backend interface
              ┌───────────────────┼──────────────────┐
          local-nft       suricata-inline    firewall-api / switch-port
```

`phry-packd` sits alongside: it verifies and mounts signed **domain packs** (dissectors,
detection content, asset classification, compliance mappings, report templates) and
verifies **entitlements** against the TPM-held device key, entirely offline.

`phry-configd` sits beside all of this: it owns `/etc/phryktoria/config.toml`,
validates it against a schema, and renders every downstream configuration file
(networkd units, `suricata.yaml`, Zeek node config, responder policy). No component
is configured by hand.

## The three abstractions

The project deliberately supports multiple variants in three dimensions. Each is
an interface with implementations behind it, so complexity is additive rather than
multiplicative. See `docs/adr/0004`, `0005`, `0006`.

### 1. Capture modes

| Mode | Interfaces | Suricata | Forwarding | Can block |
|---|---|---|---|---|
| `mirror` | 1× promiscuous; carries the management IP by default (ADR-0014 — no-IP capture is a hardening option with a dedicated management NIC) | af-packet IDS | off | indirectly |
| `bridge` | 2× in `br0` | af-packet peered, `copy-mode: ips` | bridged | yes |

Mode is selected in config and applied by `phry-configd` at boot. Switching to
`bridge` uses a confirm-or-revert pattern: if the operator does not confirm within
a timeout, the previous mode is restored. Gateway/router mode is explicitly out of
scope (`docs/adr/0004`).

### 2. Response backends

`phry-responder` separates *deciding* from *acting*. The policy engine consumes the
alert bus and emits intents; a backend implements:

```
block(target, ttl, reason) -> ActionResult
unblock(action_id)         -> ActionResult
health()                   -> Health
capabilities()             -> {dry_run, granularity, max_ttl}
```

Backends: `null` (dry-run), `local-nft`, `suricata-inline`, `firewall-api`,
`switch-port`. Each is a separate package behind a PACKAGECONFIG.

Mandatory safety properties, enforced in the policy engine and not delegated to
backends: global mode (`monitor` | `dryrun` | `enforce`, default `monitor`), TTL on
every action, seeded allowlist (gateway, DNS, management address, operator MAC),
rate limit with circuit breaker, append-only audit log, single-command rollback.

### 3. Detection sources

All detectors emit the same normalised alert schema onto the alert bus:

- **Suricata** — signature detection and, in bridge mode, enforcement.
- **Zeek** — connection/protocol metadata; the feature source for ML.
- **phry-infer** — native ONNX/tflite anomaly detection over Zeek connection
  features. Bounded memory, no Python at runtime. First-class.
- **Slips** — optional, shipped as an OCI container in the `full` image only, to
  keep its Python/Redis dependency graph out of the LTS branch.

## The data spine

Three data structures outlive every component that writes to them. They are defined before
implementation because none can be reconstructed later — see
`docs/business/product-strategy.md` §5 and ADR-0011.

### Asset inventory (`docs/inventory-schema.md`)
Every device observed: identity, fingerprint, classification, versions, first and last
seen, change history. Populated passively from Zeek. In OT and maritime environments this
is the most valuable output the device produces — more than the alerts — because
regulation asks for an inventory of computer-based systems and nobody has one. Versions
and vendor identifiers are stored so the same record supports **passive CVE correlation**.

### Evidence store (`docs/evidence-store.md`)
Append-only, hash-chained records of findings, configuration changes, responder actions
and updates, with periodic signed anchors and a trustworthy clock from the carrier's RTC.
This is what a surveyor or auditor accepts. Retrofitting it invalidates every prior record.

### Domain packs (`docs/domain-packs.md`)
The unit of vertical expansion. Signed, versioned, with a manifest. Adding maritime or OT
support means authoring a pack, not changing core code (ADR-0010).

## Two more abstractions

### Dissector plugins
Protocol support (NMEA 2000, Modbus, IEC 61850, DICOM…) enters through a Zeek/Spicy plugin
boundary carried in a domain pack. Never a core-code change.

### Update transport
Rule, model, pack and firmware updates all move through one transport interface with two
implementations: network, and signed bundles on removable media. Air-gapped and
disconnected operation is the target case, not an edge case.

## Multi-tenancy

Tenant identifiers exist in the data model from v0.1 even though the first releases have
exactly one tenant. The MSP variant is blocked permanently if they are not added now.

## Images

| Image | Contents |
|---|---|
| `phryktoria-image-minimal` | Suricata, configd, responder (`null`, `local-nft`), dashboard |
| `phryktoria-image` | + Zeek, phry-infer, firewall-api backend |
| `phryktoria-image-full` | + podman, Slips, switch-port backend |

Domain packs are installed at runtime, not baked into images — a pack is data plus signed
plugins, and its lifecycle is independent of the firmware release.

## Layer structure

- `meta-phryktoria-core` — software recipes only. Consumable without our distro policy.
- `meta-phryktoria-distro` — DISTRO definition, image recipes, security posture.
- `meta-phryktoria-bsp` — machine configs and tuning for `raspberrypi5` and `phryktoria-cm5`.

This split is what allows others to reuse our recipes and is a requirement for
Yocto Project Compatible status.
