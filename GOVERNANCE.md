<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# Governance

## Open-core commitment

The following remain under an OSI-approved open source licence permanently. This
commitment is deliberately made before the project has commercial leverage, and it
will not be narrowed retroactively:

- All Yocto layers, recipes, machine configurations and build manifests (MIT)
- `phry-configd`, `phry-responder`, `phry-dashboard`, `phry-infer`,
  `phry-inventory`, `phry-evidence`, `phry-packd`, and the alert-bus daemon of
  ADR-0013 (AGPL-3.0-only)
- Integration with Suricata, Zeek and the optional Slips container
- The response backend interface and every backend implemented in this repository
- Documentation, threat model and compliance material

The commercial boundary is domain-pack **content** and entitlement **issuance**
(the signing keys) — never the manager code that verifies and loads them, and never
a customer's own evidence export (ADR-0011).

## What is commercial

- Curated detection rule and model feeds, and their update service
- Fleet management, multi-site aggregation and long-term retention services
- Manufactured hardware, provisioning, warranty and support
- Commercial licences for organisations that cannot accept AGPL terms

## Decision making

The project is currently maintained by its founder on behalf of Outis Labs (BDFL model), with all structural
decisions recorded as ADRs in `docs/adr/`. As the contributor base grows this will
move to a maintainers group with documented review requirements. Any change to this
governance model is itself an ADR and is announced before it takes effect.

## Trademark

The Phryktoria name and marks are held by Outis Labs. The software licence does not
grant trademark rights: forks may use the code, not the name. A trademark usage
policy will be published before v1.0.
