<!-- SPDX-FileCopyrightText: © 2026 Outis Labs -->
<!-- SPDX-License-Identifier: CC-BY-4.0 -->

# Development workflow

## Working on a task

1. Start from `RULES.md`, the working agreement for this repository.
2. Point at a task from `docs/first-tasks.md` — they are ordered and have acceptance
   criteria.
3. Read `ARCHITECTURE.md` and the relevant ADRs before proposing
   an approach. If a proposal repeats something an ADR already rejected, argue with the ADR
   rather than re-arguing.
4. Structural changes require a new ADR in the same commit.

## Remote builder

Image builds run on an on-demand cloud build server, not the development
machine (PLAN.md, T2 infrastructure note). The lifecycle is driven from the
repository root:

```bash
tools/remote-build.sh up        # create (from latest snapshot if one exists;
                                #   first ever boot bootstraps Ubuntu 24.04)
tools/remote-build.sh build     # kas build in a tmux session, survives disconnects
tools/remote-build.sh log       # follow the newest build log
tools/remote-build.sh shell     # attach to the build tmux / get a shell
tools/remote-build.sh fetch     # rsync deploy images to ./artifacts/
tools/remote-build.sh status    # what exists, what is billing
tools/remote-build.sh down      # snapshot + delete — ALWAYS end sessions with this
```

Rules:

- **`down` when you stop working.** The server bills while it exists, even
  powered off; a snapshot costs cents. `status` warns when billing is running.
- **Minimal uptime is a project rule.** Prepare everything locally first —
  edits, commits, pushes — then `up`, build immediately, `fetch`, `down`.
  The server never exists while documentation is being written or decisions
  are being thought about, and never overnight. Each work session records its
  approximate spend.
- The builder clones this repository **anonymously over HTTPS** and must never
  hold credentials, API tokens, or any private material. Development signing
  keys (throwaway by design, T4) are the only key material ever present.
- Prerequisites on the driving machine: the `hcloud` CLI with an active
  context for the project, and the builder SSH key (`~/.ssh/phryktoria-builder`).
  Both are per-developer setup, never committed.
- `downloads/` and `sstate-cache/` live under `/build` on the server and
  persist through the snapshot cycle — cold builds are rare by design.

## Branches

- `main` — always buildable. Protected.
- `feat/<component>-<short>` — feature branches, rebased before merge.
- `release/x.y` — cut at release, receives backports only.

## Local loop

```bash
kas build kas/phryktoria-rpi5-dev.yml       # full image
kas shell kas/phryktoria-rpi5-dev.yml       # bitbake environment
bitbake -c devshell phry-configd            # iterate on one recipe
```

Component code is developed and unit-tested on the host first; the image build is the
integration step, not the edit loop. A change that requires a full image rebuild to test
is a design smell.

## Review checklist

- Does it change behaviour when `response.mode = "monitor"`? If yes, justify.
- Does it add a runtime dependency to the minimal image? Memory budget is finite.
- Does it introduce a new file format or interface? Then it needs a doc and an ADR.
- Does it weaken any control in `docs/security-architecture.md`? Then it does not merge.
