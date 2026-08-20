<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# Building Phryktoria

Image builds run on the on-demand remote builder, driven by
`tools/remote-build.sh` — see `docs/development-workflow.md` §Remote builder
for the lifecycle (`up` → `build` → `fetch` → `down`) and the rules around it.
The instructions below apply to any Linux host, remote or local.

## Host requirements
- Linux (Ubuntu 24.04 or later is what the builder and CI use)
- 8+ CPU threads, 32 GB RAM recommended (16 GB workable)
- ~100 GB free disk for the first build
- **kas ≥ 4.4** (`pip install kas`) — the manifests use kas file format
  version 14, which older kas releases refuse to parse. The remote builder
  runs kas 5.4.
- The standard Yocto host packages (`tools/builder-bootstrap.sh` is the
  authoritative list)

## Build
```bash
kas build kas/phryktoria-rpi5-bringup.yml      # TEMPORARY bring-up target, see below
kas build kas/phryktoria-rpi5-dev.yml          # development image, dev keys
kas build kas/phryktoria-rpi5.yml              # standard image
kas shell kas/phryktoria-rpi5-dev.yml          # drop into a bitbake environment
```

**Until T3 lands** the `phryktoria` distro and `phryktoria-image-*` recipes do
not exist, so the three committed image manifests cannot build yet (AUDIT-001
C11). `kas/phryktoria-rpi5-bringup.yml` is the temporary, documented override:
`core-image-minimal` under the stock `poky` distro on the same pinned layer
stack. It is deleted when T3 provides the real distro and image targets.

Images land in `build/tmp/deploy/images/raspberrypi5/`. When building remotely,
`tools/remote-build.sh fetch` copies them to `artifacts/images/` on your
machine.

The development and bring-up builds set `INHERIT += "rm_work"` to keep disk
usage bounded; drop into `kas shell` with `RM_WORK_EXCLUDE` if you need to
inspect a recipe's workdir.

## Flashing
Write the `.wic.bz2` to an NVMe drive or SD card, e.g.:
```bash
bzcat artifacts/images/raspberrypi5/<image>.rootfs.wic.bz2 \
  | sudo dd of=/dev/sdX bs=4M conv=fsync status=progress
# or, using the bmap for speed:
bmaptool copy artifacts/images/raspberrypi5/<image>.rootfs.wic.bz2 /dev/sdX
```
First boot generates unique device credentials and prints them once on the
console. (The bring-up image is stock poky: no credential generation, serial
console + HDMI only, root login enabled by poky's defaults — never deploy it.)

## Rules
- Never edit `local.conf` by hand; everything goes through `kas/`.
- Never pin a layer to a branch. Pin the SHA (RULES.md rule 4). The `branch:`
  keys next to each `commit:` are documentation and update hints, not pins.
- `build/`, `downloads/`, `sstate-cache/` and the kas layer checkouts are
  gitignored and must stay that way.

## CI
GitHub Actions runs: layer compatibility (`yocto-check-layer`), a full image build,
`cve-check`, and SBOM generation. Production signing is **not** part of CI.
