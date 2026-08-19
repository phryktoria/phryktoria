<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# RULES.md — Working agreement for the Phryktoria repository

This file is the entry point for any work in this repository.
Read it fully before making changes. Read `ARCHITECTURE.md` and the relevant
ADRs in `docs/adr/` before touching anything structural.

## What this project is

Phryktoria is a Yocto-built Linux distribution that turns a Raspberry Pi 5
(development) and a Raspberry Pi Compute Module 5 (product) into a LAN network
security monitor: it observes traffic, detects attacks with signature, behavioural
and ML detectors, serves a local web dashboard, and can act to block threats.

The name comes from the ancient Greek beacon-relay network (φρυκτωρία): towers
on mountaintops passing a warning across distance, one flame lighting the next.

It is **open core**. The open project must be genuinely useful on its own; a
commercial appliance is built on the same firmware. See `GOVERNANCE.md` for what
is permanently open and `docs/adr/0002-licensing.md` for the licence split.

## Non-negotiable rules

1. **Never weaken a security control to make something work.** If a task appears
   to require disabling verified boot, dm-verity, signature checks, or auth,
   stop and raise it instead of working around it.
2. **No secrets in the image, ever.** No default passwords, no shared keys, no
   private keys in git. Per-device credentials are generated at first boot or
   provisioned at manufacture.
3. **Enforcement defaults to off.** Any code path that can block traffic ships
   with `mode = "monitor"` and must support dry-run.
4. **No pinning to `master`.** Every layer and source revision is a pinned SHA in
   `kas/`. Reproducibility is a hard requirement, not a preference.
5. **Licence headers are mandatory.** Every new file gets an SPDX identifier
   matching the component's licence (see below). CI enforces this.
6. **Do not vendor GPL code into AGPL components or link against `libsuricata`.**
   Cross-component communication is over IPC, never linking. This boundary
   preserves the commercial model — see `docs/adr/0002-licensing.md`.
7. **One ADR per structural decision.** If you change an interface, a licence, a
   supported topology, or the trust chain, write an ADR in the same PR.

## Licence map (SPDX headers)

| Path | Licence |
|---|---|
| `layers/**` (recipes, .bb, .bbappend, conf) | `MIT` |
| `components/**` (application code) | `AGPL-3.0-only` |
| `docs/**`, root `*.md`, `website/**` pages and docs | `CC-BY-4.0` |
| `kas/**`, `tools/**`, `schemas/**` | `MIT` |
| `.github/**`, repo dotfiles, website CSS/JS and plumbing (`.htaccess`, `robots.txt`, `sitemap.xml`, `security.txt`) | `MIT` |
| Brand images (`website/public/assets/img/**`) | `LicenseRef-Outis-Labs-Brand` — all rights reserved (ADR-0015) |

Copyright line on every file: `SPDX-FileCopyrightText: © 2026 Outis Labs`

## Where to look first

| Task | Read |
|---|---|
| Anything at all | `ARCHITECTURE.md`, `docs/adr/README.md` |
| Picking up work | `docs/first-tasks.md` — ordered, with acceptance criteria |
| Writing config handling | `docs/config-schema.md` |
| Emitting or consuming alerts | `docs/alert-schema.md` |
| Assets, classification, CVE correlation | `docs/inventory-schema.md` |
| Anything that must be provable to an auditor | `docs/evidence-store.md` |
| Adding a vertical, dissector or compliance mapping | `docs/domain-packs.md` |
| Style, SPDX, language choice | `docs/coding-standards.md` |
| Tests | `docs/testing.md` |
| Anything security-relevant | `docs/threat-model.md`, `docs/security-architecture.md` |
| Anything commercial or regulatory | `docs/compliance/cra.md`, `NAMING.md` |
| Why a segment or feature is or isn't in scope | `docs/business/market-analysis.md` |
| Variants, domain packs, irreversible schema decisions | `docs/business/product-strategy.md` |

## Repository map

- `layers/meta-phryktoria-core` — recipes for our software and third-party tools. MIT.
- `layers/meta-phryktoria-distro` — DISTRO policy, image recipes, security posture. MIT.
- `layers/meta-phryktoria-bsp` — machine tuning for `raspberrypi5` and `phryktoria-cm5`. MIT.
- `components/phry-configd` — single source of truth config; renders all downstream configs.
- `components/phry-responder` — policy engine + pluggable response backends.
- `components/phry-dashboard` — LAN-local web UI and API.
- `components/phry-infer` — ONNX/tflite inference service over Zeek features.
- `components/phry-inventory` — passive asset inventory and CVE correlation.
- `components/phry-evidence` — hash-chained, time-anchored evidence store.
- `components/phry-packd` — domain pack and entitlement manager.
- `docs/adr` — architecture decision records. Read before proposing alternatives.
- `kas` — build manifests. All builds go through kas, never raw `bitbake` setup.
- `website` — outislabs.com. Static HTML, no build step, no third-party requests.
  See `website/README.md` before editing; the CSP forbids external resources by design.

## How to work in this repo

- **Start by reading** `ARCHITECTURE.md`, then the ADRs relevant to your task.
- **Small, reviewable commits.** One concern per commit. Conventional Commits format.
- **Sign off every commit** (`git commit -s`) — DCO is required, see `CONTRIBUTING.md`.
- **Build via kas only**: `kas build kas/phryktoria-rpi5-dev.yml`.
- **Never commit** `build/`, `downloads/`, `sstate-cache/`, or any `*.key`/`*.pem`.
- When adding a third-party tool, prefer an existing upstream recipe from
  `meta-security` or `meta-openembedded` over writing our own. Record the
  decision if you must fork one.
- When unsure whether something is in scope, check `ROADMAP.md`. Scope discipline
  is the primary risk to this project — say no by default.

## Definition of done for a change

- [ ] Builds clean under `kas build` for `raspberrypi5`
- [ ] SPDX header present and correct
- [ ] ADR written if the change is structural
- [ ] Docs updated in the same PR
- [ ] No new CVE-check regressions
- [ ] Security-relevant changes noted in the PR description under "Security impact"

## Decisions that require the founder — never assume them

- Anything touching signing keys, OTP fuses, or the secure boot chain.
- Anything that changes the response backend interface contract.
- Adding a new runtime dependency to the minimal image (memory budget is tight).
- Anything that would make the CM5 carrier board hardware design a dependency.
- Changing the company or product name (see `NAMING.md` — clearance is incomplete).

## Current state

Nothing is implemented. This repository is a scaffold: documentation, ADRs, layer
skeletons and build manifests. Start at `docs/first-tasks.md` task T1 and work in order.
