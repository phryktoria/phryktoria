<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: MIT -->

# meta-phryktoria-core

Recipes for Phryktoria's own software and for third-party detection tools that need
packaging or configuration beyond what upstream layers provide.

Deliberately free of distro policy so it can be consumed by anyone building their own
image. Licence: MIT.

## Expected structure
```
recipes-phryktoria/    phry-configd, phry-responder, phry-dashboard, phry-infer,
                       phry-inventory, phry-evidence, phry-packd
recipes-ids/           zeek (ours), suricata bbappends
recipes-support/       supporting libraries
```

## Rules
- Prefer upstream recipes (`meta-security`, `meta-openembedded`) over forking.
- No `DISTRO_FEATURES` assumptions; this layer must build against a plain poky distro.
