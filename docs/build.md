<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# Building Phryktoria

## Host requirements
- Linux (Ubuntu 24.04 or later is what CI uses)
- 8+ CPU threads, 32 GB RAM recommended (16 GB workable)
- ~100 GB free disk for the first build
- `kas` (`pip install kas`), plus the standard Yocto host packages

## Build
```bash
kas build kas/phryktoria-rpi5-dev.yml          # development image, dev keys
kas build kas/phryktoria-rpi5.yml              # standard image
kas shell kas/phryktoria-rpi5-dev.yml          # drop into a bitbake environment
```

Images land in `build/tmp/deploy/images/raspberrypi5/`.

## Flashing
Write the `.wic.bz2` to an NVMe drive or SD card. First boot generates unique device
credentials and prints them once on the console.

## Rules
- Never edit `local.conf` by hand; everything goes through `kas/`.
- Never pin a layer to a branch. Pin the SHA.
- `build/`, `downloads/`, `sstate-cache/` are gitignored and must stay that way.

## CI
GitHub Actions runs: layer compatibility (`yocto-check-layer`), a full image build,
`cve-check`, and SBOM generation. Production signing is **not** part of CI.
