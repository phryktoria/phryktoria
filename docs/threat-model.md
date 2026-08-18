<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# Threat model

*A Paraphryktoreuomenos (παραφρυκτωρευόμενος) was, in ancient Greek, "one who sends
improper beacon signals" — a trusted node in the warning network transmitting false
signals to benefit the enemy. The Greeks had a word for signal injection by an
insider. It remains our most interesting adversary.*

## Assets

1. Integrity of the detection pipeline (false negatives are the product failing).
2. Integrity of the response path (an attacker with block capability owns a
   network-wide denial-of-service primitive).
3. Confidentiality of captured traffic and logs.
4. Device identity and update signing keys.
5. Availability of the monitored network, especially in `bridge` mode.

## Adversaries

| Adversary | Capability | In scope |
|---|---|---|
| Remote attacker on the monitored LAN | Full L2/L3 access, arbitrary traffic | Yes — primary |
| Malicious insider with dashboard access | Valid low-privilege credentials | Yes |
| Supply-chain attacker | Compromise of a build dependency or upstream recipe | Yes |
| Attacker with brief physical access | Reboot, media insertion, console | Yes — partially |
| Attacker with sustained physical possession | Board removal, memory probing, PCIe DMA | **No — assumed to win** |

## Key threats and mitigations

- **Signal injection / detector poisoning** — crafted traffic designed to trigger
  blocks against legitimate hosts. Mitigations: monitor-only default, allowlist,
  rate limit + circuit breaker, TTL on all actions, audit trail.
- **Evasion** — fragmentation, encryption, timing. Documented honestly; Zeek
  metadata and ML anomaly detection reduce but do not eliminate it.
- **Compromise of the appliance itself** — it sees all traffic and can block.
  Mitigations: read-only verified rootfs, minimal attack surface, no inbound cloud,
  mandatory auth, responder API isolated from the dashboard process.
- **Malicious update** — signed RAUC bundles, anti-rollback counters, production
  keys in an HSM outside CI.
- **Availability in bridge mode** — hardware fail-open bypass on the carrier board,
  watchdog, confirm-or-revert on mode change.

## Explicit non-goals

- Resistance to a well-resourced attacker with the board in hand. The platform does
  not scramble SDRAM and PCIe devices can read memory; we do not claim otherwise.
- Protection against attacks the sensor cannot see (traffic on an unmirrored VLAN).
- Protection of data at rest against an attacker who also holds the TPM.
