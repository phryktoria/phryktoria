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
