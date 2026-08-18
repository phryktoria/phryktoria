<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# EU Cyber Resilience Act — compliance notes

*Not legal advice. Confirm everything here with counsel before placing a product on the
EU market.*

## Why this applies

Selling this device in the EU makes the company a manufacturer of a product with
digital elements. The CRA entered into force on 10 December 2024. Reporting obligations
apply from **11 September 2026**; main obligations from **11 December 2027**.

## Reporting timeline (from 11/09/2026)

For actively exploited vulnerabilities and severe incidents:

| Stage | Deadline |
|---|---|
| Early warning | 24 hours |
| Full notification | 72 hours |
| Final report | 14 days after a corrective measure |

Reports go to the CSIRT of the member state of main establishment. Because the company
is Greek, this is the Greek national CSIRT — confirm the current designated authority.

## Standing obligations

- Maintain an SBOM for every release (`docs/compliance/sbom.md`)
- Remediate vulnerabilities without delay
- Distribute security updates promptly, automatically where possible
- Operate a coordinated vulnerability disclosure policy with a single point of contact
  (`SECURITY.md`)
- Technical documentation and EU declaration of conformity
- Declare a support period, and honour it

## Open questions requiring counsel

1. **Product classification.** Intrusion detection and prevention systems appear by name
   in the CRA's important-products annex. If this product falls in the higher class,
   self-assessment may not be available and a notified body is required — a long lead
   time that must be planned for, not discovered.
2. **Support period vs LTS window.** Yocto wrynose is supported to April 2030. A five-year
   support period declared from a 2027 launch requires a mid-life LTS migration.
3. **Open source contributor status.** The CRA treats individual open source contributors
   differently from manufacturers; the boundary between the open project and the
   commercial product must be documented.
4. **Radio equipment.** Selecting a non-wireless CM5 SKU avoids RED / EN 18031 entirely.
   Confirm no other radio is present on the carrier.

## Note

Almost everything the CRA requires — SBOM, CVE tracking, signed updates, disclosure
policy — is already in the roadmap. This is formalisation, not new work.
