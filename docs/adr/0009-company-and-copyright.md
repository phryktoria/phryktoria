<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# ADR-0009: Company, copyright and trademark ownership

**Status:** accepted (trademark clearance outstanding)
**Date:** 17/08/2026

## Context
The open project and the commercial appliance need a single legal owner for copyright
assignment under the CLA, for the trademark, and for CE marking and CRA manufacturer
obligations. The company name should read global rather than Greek, while the entity
itself is Greek. Earlier candidates were rejected after namespace checks: Nexal (three
software/AI entities plus Nexalus Labs), Kaleon, Cairn, Talus, Klarion, Kytera.

## Decision
The company is **Outis Labs**, a Greek legal entity, at `outislabs.com`.

*Outis* (Οὖτις, "nobody") is the pseudonym Odysseus gives Polyphemus. It pairs with the
product: the beacon chain announcing Troy's fall is Aeschylus, the Odyssey its aftermath —
one mythological world rather than two unrelated names.

Copyright lines read `SPDX-FileCopyrightText: © 2026 Outis Labs`. The company holds the
Phryktoria trademark; the software licence grants no trademark rights.

## Consequences
- **Search competition, permanently.** Outis is a major character in the game *Limbus
  Company* with an active fandom and heavily indexed wikis. Brand searches will surface
  it. Video games are also Class 9, so this is flagged to counsel — it is search noise,
  not a known trademark conflict, but it must be checked rather than assumed.
- **Inverted semantics, accepted deliberately.** Outis is the alias that defeats a
  watchman; our product is the watchman. Security practitioners will read this as
  fluency with the adversary; some enterprise buyers will not decode it at all. The
  product name carries the defensive meaning, so the company name does not have to.
- In Greek, Ούτις reads plainly as "nobody" on invoices and GEMI filings.
- CRA incident reporting goes to the Greek national CSIRT (member state of main
  establishment). Confirm the current designated authority.
- The entity carries CE-marking manufacturer responsibility and product liability;
  ring-fence it from unrelated revenue.
- GEMI registration requires a Greek-character rendering alongside the Latin name.

## Alternatives considered
Scarp Labs (cleanest namespace, defensive meaning pointing the right way, no mythological
link — rejected in favour of the Homeric coherence); Nexal Labs (rejected on namespace);
Greek-language company names (rejected — the company reads global, the product carries
the Greek story); using an existing entity (rejected — hardware liability is ring-fenced).
