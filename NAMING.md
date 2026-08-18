<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# Naming

**Product / project:** Phryktoria
**Company:** Outis Labs (Greek legal entity; Greek-character rendering required at GEMI)
**Copyright line:** `SPDX-FileCopyrightText: © 2026 Outis Labs`

## Status of clearance

| Check | Result | Action |
|---|---|---|
| Phryktoria — company namespace | Clear in the PH+K spelling | Register domains, GitHub org, crates.io, PyPI |
| Phryktoria — nearby spellings | `fryktoria.com` is a Greek telecom/IT consultancy; `phryctoria` used by two academic repos and an IBM paper | Flag phonetic similarity to counsel |
| Outis Labs — company namespace | Clear. No Outis in tech, security or software | Class 9/42 clearance before filing |
| Outis — other occupants | A major character in the game *Limbus Company* (Project Moon), heavily indexed. Video games are also Class 9 | Flag to counsel; expect permanent search-result competition |
| Domains | `outislabs.com` confirmed available | Register it as canonical, plus `outis-labs.com` and `outislabs.eu` as 301 redirects |
| EUIPO / DPMA registers | **Not checked.** Live databases | Attorney clearance, Classes 9 and 42 |

Nothing here is a substitute for a professional clearance search. Do not announce
publicly or file at EUIPO before it is done.

## Changing the company name

The company name appears in a small, fixed set of places by design:

```bash
grep -rl 'Outis Labs' . | xargs sed -i 's/Outis Labs/NEW NAME/g'
grep -rl 'outislabs.com' . | xargs sed -i 's/outislabs.com/newdomain.tld/g'
```

Files affected: `GOVERNANCE.md`, `LICENSE.md`, `CLA.md`, `SECURITY.md`,
`CODE_OF_CONDUCT.md`, `SUPPORT.md`, `MAINTAINERS.md`, `NAMING.md`, and the SPDX
copyright convention in `docs/coding-standards.md`.

The **product** name is deliberately harder to change — it is embedded in layer names,
the DISTRO name, package prefixes and the CLI binary. Treat `Phryktoria` as fixed.

## Reserve immediately

- Domains: `phryktoria.{com,eu,io}` plus the `fryktoria` / `phryctoria` spellings (redirect)
- GitHub organisation: `phryktoria` — **done, created 2026-08-18.** Sole, canonical
  org; the repository is `github.com/phryktoria/phryktoria`.
- Package registries: `phryktoria` on crates.io, PyPI, npm
- `outislabs.com` (canonical, registered), `outis-labs.com` and `outislabs.eu` as 301 redirects

No `outislabs` GitHub organisation is created: `outislabs`, `outis-labs` and `outis`
are taken (the first by an active individual user whose profile appears to reference
"Outis Labs" — screenshot retained for the trademark-clearance file). Name-release and
trademark routes were rejected as slow, uncertain and unnecessary; the company
identity lives at `outislabs.com` only (decision of 2026-08-18, recorded in
the internal operations log).
