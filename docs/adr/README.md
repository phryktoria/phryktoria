<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# Architecture decision records

Read these before proposing a structural alternative. If an ADR already rejected an
approach, argue with the ADR rather than reopening the discussion from scratch.

| ADR | Decision |
|---|---|
| 0001 | Project name — Phryktoria |
| 0002 | Open-core licensing: MIT metadata, AGPL-3.0-only code, CLA required |
| 0003 | Yocto 6.0 wrynose LTS, kas with pinned SHAs |
| 0004 | Capture topology as runtime-selectable modes; gateway mode out of scope |
| 0005 | Pluggable response backends with a central policy engine |
| 0006 | Detection stack: Suricata + Zeek + native ONNX; Slips containerised and optional |
| 0007 | Root of trust: platform secure boot extended with dm-verity, LUKS, TPM |
| 0008 | Hardware: Pi 5 for development, CM5 for product; carrier requirements fixed |
| 0009 | Company, copyright and trademark ownership |
| 0010 | Product variants as domain packs, not product lines |
| 0011 | Evidence store and asset inventory as first-class data |
| 0012 | Key-provider abstraction: `tpm` \| `file`, provider class recorded in every signed artifact |
| 0013 | Alert bus owned by `phry-busd`; per-consumer bounded queues with drop counters |
| 0014 | Management networking: single-NIC mirror default, dashboard binds to the management address |
| 0015 | Licence map completion: website CC-BY-4.0/MIT, brand images all rights reserved |
| 0016 | Evidence store on disk exhaustion: chain compaction, hashes and anchors retained |
| 0017 | Machine-readable schemas: `schemas/v<N>/`, MIT, normative over the prose docs |
| 0018 | Canonical JSON (RFC 8785) and detached signatures for all signed artifacts |

New ADRs use `0000-template.md`. Number sequentially, never renumber, mark superseded
rather than deleting.
