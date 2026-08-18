<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# Configuration schema

`/etc/phryktoria/config.toml` is the single source of truth. `phry-configd` validates
it and renders every downstream configuration file. Nothing else is edited by hand.

## Principles

- **Validation before apply.** A config that fails validation must never reach a
  render step. A bad config must not be able to brick a boot.
- **Atomic apply.** Render to a staging directory, validate, swap, reload. Never
  partial state.
- **Every field has a default.** An empty config file must produce a working,
  monitor-only, mirror-mode device.
- **Schema is versioned.** `schema_version` is mandatory; migrations are explicit.

## Draft structure

```toml
schema_version = 1

[device]
hostname   = "phryktoria"
timezone   = "UTC"

[capture]
mode       = "mirror"          # "mirror" | "bridge"
interfaces = ["eth0"]          # 1 for mirror, exactly 2 for bridge
promiscuous = true
confirm_timeout_seconds = 300  # bridge mode: revert if unconfirmed

[management]
interface  = "eth0"            # default: the capture interface (single-NIC mirror, ADR-0014).
                               # A dedicated management interface is recommended when available.
address    = "dhcp"            # or CIDR
allow_from = ["192.168.1.0/24"]

[detection.suricata]
enabled  = true
ruleset  = "et-open"
threads  = "auto"

[detection.zeek]
enabled  = true
scripts  = ["base", "policy/protocols"]

[detection.infer]
enabled        = false
model          = "/var/lib/phryktoria/models/conn-anomaly-v1.onnx"
baseline_days  = 14            # learning period before alerts are emitted
memory_limit_mb = 512

[response]
mode        = "monitor"        # "monitor" | "dryrun" | "enforce"
backends    = ["null"]
default_ttl_seconds = 3600
max_actions_per_hour = 20      # circuit breaker
allowlist   = ["gateway", "dns", "management"]   # symbolic, resolved at boot

[response.firewall_api]
vendor = "opnsense"
url    = "https://192.168.1.1"
# credentials are NOT stored here — see docs/security-architecture.md

[inventory]
enabled            = true
cve_correlation    = true
cve_feed           = "local"       # "local" | "bundle" — never an outbound call by default
new_device_alerts  = true

[evidence]
enabled            = true
anchor_interval_minutes = 60
time_source        = "rtc"         # "rtc" | "gnss" | "ntp"; degraded sources are recorded
retention_days     = 400           # outlives an annual audit cycle

[packs]
installed          = []            # verified against signatures at boot
allow_unsigned     = false         # schema-rejected if set true

[fleet]
enabled            = false
tenant_id          = "default"
learning_participation = false     # model updates only; raw traffic never leaves

[storage]
retention_days      = 30
pcap_enabled        = false
pcap_retention_gb   = 20

[dashboard]
listen      = "management:8443"  # symbolic: the management address (ADR-0014); never 0.0.0.0
tls_mode    = "device-ca"
auth_required = true           # cannot be set false
```

## Rendering targets

| Source section | Renders |
|---|---|
| `[capture]`, `[management]` | systemd-networkd units, interface state |
| `[detection.suricata]` | `suricata.yaml`, af-packet stanza per mode |
| `[detection.zeek]` | Zeek node config and local script loader |
| `[response]` | responder policy file, nftables base ruleset |
| `[inventory]` | phry-inventory service config, CVE feed location |
| `[evidence]` | phry-evidence service config, anchor timer |
| `[packs]` | phry-packd verification policy and install list |
| `[fleet]` | fleet agent config (disabled by default) |
| `[storage]` | retention timers, log rotation |
| `[dashboard]` | service unit, TLS material paths |

## Rules for implementers

- `auth_required = false` must be rejected by the schema, not merely ignored.
- `packs.allow_unsigned = true` must be rejected by the schema. There is no override.
- `fleet.learning_participation` is opt-in and, when enabled, transmits model updates and
  summary statistics only — never captured traffic, never packet contents.
- `capture.mode = "bridge"` with fewer than two interfaces is a validation error.
- `dashboard.listen` resolves to the management address (ADR-0014). Binding to all
  interfaces (`0.0.0.0` / `::`) is a validation error.
- No credentials or secrets in this file. Ever. Secrets live in the TPM-backed store.
- Unknown keys are an error, not a warning — typos in security config are dangerous.
