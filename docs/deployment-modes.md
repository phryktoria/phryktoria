<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# Deployment modes

## Why this matters first

A switch forwards unicast frames only to the destination port. Plugged into an ordinary
access port, the device sees broadcast, multicast, ARP, DHCP and mDNS — and nothing
else. Visibility must be arranged deliberately.

## `mirror` — SPAN/monitor port

The switch copies traffic to the port the device is on.

- Safe: the device cannot affect the network it watches.
- Requires a managed switch and a correctly configured SPAN session.
- Prevention is indirect: the device asks a firewall or switch to act.
- Mirror sessions drop frames under oversubscription; the dashboard surfaces this.

## `bridge` — inline

The device sits between the switch and the router/AP, bridging two interfaces.

- Real enforcement: Suricata runs in IPS mode and drops matching traffic.
- The device becomes a single point of failure. A hardware fail-open bypass is
  required on the product; on a development Pi, expect an outage if it dies.
- Throughput is bounded by the slower interface — on a Pi 5, the USB NIC.
- Switching into this mode uses confirm-or-revert: no operator confirmation within the
  timeout means the previous mode is restored.

## Choosing

Start in `mirror` with enforcement off. Move to `bridge` only after the ruleset has been
tuned against the actual network for at least two weeks. This is not caution for its own
sake: automated blocking on an untuned ruleset will lock someone out of their own
network.

## Out of scope

Gateway/router mode. See `docs/adr/0004-capture-modes.md`.
