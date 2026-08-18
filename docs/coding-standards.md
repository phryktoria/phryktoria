<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# Coding standards

## Every file

<!-- REUSE-IgnoreStart -->
```
# SPDX-FileCopyrightText: © 2026 Outis Labs
# SPDX-License-Identifier: AGPL-3.0-only      (or MIT / CC-BY-4.0 per LICENSE.md)
```
<!-- REUSE-IgnoreEnd -->

## Languages

| Component | Language | Rationale |
|---|---|---|
| `phry-configd` | Go | Single static binary, good templating, no runtime deps |
| `phry-responder` | Go | Same, plus straightforward plugin/backend structure |
| `phry-dashboard` | Go + embedded SPA | One binary, embedded assets, small memory footprint |
| `phry-infer` | Rust or C++ | ONNX Runtime bindings, hard memory ceilings |
| Recipes | BitBake | |
| Tooling | POSIX sh or Python | |

No Python at runtime on the device. Python is a build-time and tooling language only.

## Go

- `gofmt`, `go vet`, `staticcheck` clean. Errors wrapped with context, never discarded.
- No global mutable state. Dependency injection over package-level singletons.
- Every exported function that can act on the network has a dry-run path.

## BitBake

- One recipe per upstream component; `.bbappend` for upstream recipes we only configure.
- `LIC_FILES_CHKSUM` always set and verified — never `CLOSED`, never skipped.
- `SRC_URI` pins a tag or SHA. Never a branch.
- `PACKAGECONFIG` for every optional feature. Nothing optional is unconditional.

## Security-sensitive code

- Anything that parses attacker-controlled input is fuzzed. This includes the Zeek log
  reader and the alert bus decoder.
- Anything that can block traffic has a test asserting the monitor-mode default.
- Anything touching keys is reviewed by a second pair of eyes before merge. If no second
  maintainer exists yet, it waits.

## Commits

Conventional Commits. Scope is the component: `feat(configd):`, `fix(responder):`,
`docs(adr):`, `build(kas):`. Every commit signed off (`git commit -s`).
