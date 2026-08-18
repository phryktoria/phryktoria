<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# Security architecture

## Chain of trust

```
BootROM (immutable, in silicon)
  └─ verifies second-stage bootloader signed by Raspberry Pi
      └─ bootsys checks our public key against the customer key hash in OTP
          └─ boot.img (kernel + initramfs), signed by us
              └─ dm-verity roothash in signed kernel cmdline   <-- ours
                  └─ read-only verified rootfs
                      └─ LUKS data partition, key sealed to TPM
```

Platform-provided verification ends at `boot.img`. Everything below that is ours to
build — which is why dm-verity is a v0.1 item and not a later hardening pass.

## Key management

- **Development keys**: public halves only in `keys/dev/`. Lab builds only, never
  trusted by production images.
- **Production signing keys**: held in an HSM. CI never holds them. Signing is a
  separate, audited, manually triggered step.
- The customer key hash burned into OTP is **irreversible**. Compromise of that
  private key is unrecoverable for deployed devices. The key ceremony is a
  business-critical process requiring documented dual control.

## Device identity

- Per-device X.509 certificate provisioned at manufacture; private key generated
  on-device in the TPM/secure element and never exported.
- No shared secrets in any image. No default passwords, ever.
- First-boot credentials are unique per device and must be changed on first login.
- mTLS for any optional management service; no inbound internet connections.

## Update security

- RAUC A/B slots; bundles signed with the production key.
- Anti-rollback counters prevent pinning a device to a vulnerable release.
- Failed updates fall back to the previous slot automatically.

## Hardware dependencies (CM5 carrier board)

The security trust base depends on carrier hardware that cannot be retrofitted in
software. The authoritative list of the **ten** revision-A carrier requirements is
`docs/adr/0008-hardware-platform.md` — this document deliberately does not carry a
copy, because a stale copy here once under-stated the trust base (AUDIT-001 C5).
Security-critical among them: the TPM/secure element (key storage, ADR-0012), the
battery-backed RTC (evidence timestamps, ADR-0011), the fail-open bypass relay, the
intrusion switch, and the disable-able debug UART.
