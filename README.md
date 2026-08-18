<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# Phryktoria

**A Yocto-based network security monitoring appliance for Raspberry Pi 5 / CM5.**

> φρυκτωρία — the ancient Greek beacon network: towers on mountaintops, each
> visible to the next, passing a warning across the country one flame at a time.

Phryktoria builds a hardened, immutable Linux image that turns a Raspberry Pi into
a network security monitor for a LAN. It captures traffic from a mirror port or
inline bridge, detects threats using Suricata, Zeek and ML-based detectors, serves
a local web dashboard, and can act on detections through pluggable response backends.

## Status

**Pre-alpha.** Under active development toward v0.1. Nothing here is production ready.

## Design principles

- **Immutable and verified** — read-only, dm-verity-protected rootfs, signed A/B updates.
- **Safe by default** — monitor-only out of the box. Blocking is opt-in, rate-limited,
  and every automated action expires.
- **Reproducible** — every build is pinned; the same manifest produces the same image.
- **Honest about limits** — published throughput numbers, documented threat model,
  no marketing claims the hardware cannot meet.

## Quick start (development)

```bash
# Prerequisites: a Linux host, ~100 GB free disk, kas installed
pip install kas
kas build kas/phryktoria-rpi5-dev.yml
```

See `docs/build.md` for the full setup and `docs/hardware.md` for what to buy.

## Documentation

| Document | Purpose |
|---|---|
| `ARCHITECTURE.md` | System design and component boundaries |
| `docs/deployment-modes.md` | Mirror, bridge and their trade-offs |
| `docs/threat-model.md` | What we defend against, and what we do not |
| `docs/security-architecture.md` | Chain of trust, identity, update security |
| `docs/adr/` | Architecture decision records |
| `ROADMAP.md` | Milestones and scope boundaries |
| `docs/first-tasks.md` | Ordered implementation backlog with acceptance criteria |
| `docs/config-schema.md` | The single source of truth config format |
| `docs/alert-schema.md` | Normalised alert schema all detectors emit |
| `NAMING.md` | Name status, clearance state, how to change it |
| `website/` | outislabs.com — static site, deployment instructions |

## Licence

Open core, licensed per component. Yocto metadata is MIT; application code is
AGPL-3.0-only; documentation is CC-BY-4.0. See `LICENSE.md`.

## Security

Please do not open public issues for vulnerabilities. See `SECURITY.md`.

---

Phryktoria is built by **Outis Labs** — Οὖτις, "nobody", the name Odysseus gave the
Cyclops. The beacon chain that announced the fall of Troy and the journey home from it
belong to the same story. The name and marks are held by Outis Labs; the
software licence grants no trademark rights.
