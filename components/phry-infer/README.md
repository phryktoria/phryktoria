<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: AGPL-3.0-only -->

# phry-infer

Native ONNX/tflite anomaly detection over Zeek connection features. Bounded memory, no
Python at runtime.

**Licence:** AGPL-3.0-only. **Status:** not implemented. **Milestone:** v0.4.

## Design
- Feature extractor consuming Zeek `conn.log` (and later `dns`, `ssl`)
- Fixed-size inference service with a hard memory ceiling and backpressure
- Emits the same normalised alert schema as Suricata and Zeek
- Models are versioned, signed artifacts from a separate training repository

## Honesty requirements
- Public IDS datasets (CIC-IDS2017, UNSW-NB15, CTU-13) do not transfer to a real LAN.
  Do not publish their scores as product metrics.
- An on-site baseline learning period is required before anomaly output is meaningful.
- Documented false-positive behaviour, and no enforcement action from ML alerts alone
  until the model has a demonstrated on-site baseline.
