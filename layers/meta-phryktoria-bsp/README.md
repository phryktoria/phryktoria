<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: MIT -->

# meta-phryktoria-bsp

Machine configuration and tuning for `raspberrypi5` (development) and
`phryktoria-cm5` (product).

Licence: MIT. Depends on `meta-raspberrypi`.

## Expected structure
```
conf/machine/phryktoria-cm5.conf
recipes-bsp/                      bootloader config, OTP/secure boot glue
recipes-kernel/linux/             capture-oriented kernel config fragments
```

## Notes
- Kernel fragments here tune ring buffers, AF_PACKET and NIC offloads for capture.
- Secure boot key material is never stored in this layer; only references to it.
