<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# Hardware

## Development (Raspberry Pi 5)

| Item | Note |
|---|---|
| Raspberry Pi 5, 16 GB | 8 GB is the floor; 16 GB for the full stack with Slips |
| NVMe HAT + NVMe SSD | Required. Log and PCAP volume destroys SD cards |
| Active cooler | Sustained full load on four cores |
| USB3 2.5G NIC (RTL8156) | For `bridge` mode or as a dedicated management interface (ADR-0014); documented throughput penalty in bridge |
| Managed switch with SPAN | Required for `mirror` mode |

The PCIe 2.0 x1 slot is singular: NVMe and a PCIe NIC compete for it. On the Pi 5 we
choose NVMe and accept USB for the second interface. The CM5 carrier removes this
compromise.

**SPAN-ingress caveat (ADR-0014):** the single-NIC mirror default puts management on
the capture interface — but many switches disable ingress on mirror ports, i.e. the
SPAN port delivers copied traffic and silently drops everything the device transmits.
On such switches, single-NIC management is unreachable: either enable ingress
forwarding on the mirror port or use a dedicated management interface. Check this
before deployment, not after.

## Realistic throughput

Suricata on four Cortex-A76 cores with a tuned ET Open ruleset: roughly 200–500 Mbps
sustained, lower with full DPI on TLS/HTTP-heavy traffic. Mirroring a saturated 1 Gb
link into a 1 Gb NIC will drop packets during bursts.

Publishing honest measured numbers is a project commitment, not a nice-to-have.

## Product (CM5 carrier)

See `docs/adr/0008-hardware-platform.md` for the fixed revision-A requirements.
