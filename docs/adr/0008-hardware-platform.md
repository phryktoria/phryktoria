<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# ADR-0008: Hardware platform — Pi 5 for development, CM5 for product

**Status:** accepted
**Date:** 17/08/2026

## Context
The open project must be reproducible on hardware anyone can buy; the commercial
appliance needs a form factor, a carrier board and EU conformity.

## Decision
`raspberrypi5` is the reference development machine. `phryktoria-cm5` is the product
machine, on a custom carrier board.

Carrier board requirements, fixed in revision A:
1. TPM 2.0 or secure element on SPI
2. Hardware fail-open bypass relay for bridge mode
3. Second NIC on PCIe (not USB)
4. Debug UART present but disable-able
5. **Non-wireless CM5 SKU** — no radio removes RED / EN 18031 conformity work entirely
6. Active cooling sized for sustained full load on all four cores
7. Battery-backed RTC — evidence timestamps must be trustworthy without network time
8. Enclosure intrusion switch on a GPIO — physical tamper evidence
9. GNSS header, optional fit — time and position stamping for maritime evidence
10. Rugged tier only: 9–36 V DC input, extended-temperature parts, conformal coating

Requirements 7–10 were added by ADR-0010 (variants and domain packs) and
`docs/business/product-strategy.md`. They are hardware, not firmware: missing them in
revision A means a respin and re-testing.

## Consequences
- Development images and product images share everything above the BSP layer.
- Pi 5 users get a documented throughput penalty in bridge mode due to the USB NIC.
- Any of the ten requirements missed in revision A means a board respin and re-testing.

## Alternatives considered
x86 mini-PC (more throughput, worse cost and supply story); Pi 5 as the shipped
product (no carrier control, no TPM, no bypass relay).
