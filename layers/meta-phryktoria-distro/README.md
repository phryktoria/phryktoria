<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: MIT -->

# meta-phryktoria-distro

The `phryktoria` DISTRO definition, image recipes and security posture.

Licence: MIT.

## Expected structure
```
conf/distro/phryktoria.conf     DISTRO definition, features, security flags
recipes-core/images/            phryktoria-image-minimal / -image / -image-full
recipes-core/                   read-only rootfs, dm-verity, systemd policy
```

## Posture (enforced here, not per-recipe)
- systemd, read-only rootfs, overlay for state
- no `debug-tweaks` in production images
- trimmed `DISTRO_FEATURES` (no x11, no wayland, no bluetooth, no wifi)
- signed RAUC bundles, dm-verity enabled
