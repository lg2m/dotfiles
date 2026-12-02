---
title: "0013. Waypoint CI runs on persistent, trusted runners on mimir"
description: Two persistent organization runners on mimir serve Waypoint-Interactive's trusted CI; GitHub's runner group policy is the access boundary.
---

- Date: 2026-10-20, revised 2026-12-02

## Context

Waypoint-Interactive wants an always-online runner that shows Idle between
jobs and can serve trusted repositories. mimir already runs veyr-lang runners,
whose registrations and tokens must not change. A disposable,
operator-started VM per job was considered, and rejected in favour of persistent registration.

## Decision

- Two registrations through the standard `services.github-runners` module,
  scoped to `https://github.com/Waypoint-Interactive`:

  | Runner | Unit | Label | Limits |
  |--------|------|-------|--------|
  | `mimir-waypoint` | `github-runner-waypoint-mimir` | `waypoint-trusted` (fast checks) | 4 CPUs, 8 GiB |
  | `mimir-waypoint-full` | `github-runner-waypoint-mimir-full` | `waypoint-full` (full qualification) | 4 CPUs, 10 GiB |

  Separate services keep a long full run from blocking the fast queue. Both run
  inside the existing `github-runners` slice (20 GiB total).
- Each runner has a dedicated system user with Docker access (CI needs databases
  and containers).
- **The access boundary is GitHub's runner group**: the group allows only the
  `idle` repository and exactly
  `Waypoint-Interactive/idle/.github/workflows/ci.yml@refs/heads/main`. Labels
  and repository selection alone aren't a boundary.
- The workspace (`/var/lib/<name>-work`) and a persistent CI state directory
  (`IDLE_CI_STATE_DIR`) live outside the registration state, so neither
  reconfiguration nor workspace cleaning deletes the other.
- The token is a file read at runtime: `github-runner/waypoint` from sops once
  mimir is enrolled, or `/etc/idle-ci/github-token` until then ([0006](0006-secrets.md)).
  NixOS owns runner updates; self-update is off.

## Consequences

- The runners show as Idle between jobs and start at boot.
- Docker access is effectively root on mimir, so every admitted workflow
  writer is trusted with the machine. This isn't an isolation boundary for
  untrusted PR code, and no production credentials are supplied.
- Workflows must opt in by selecting the labels.
- `tests/waypoint-runner-workspace.nix` (a flake check) boots VMs to prove the
  workspace layout survives restarts and registration cleanup.

## Alternatives considered

- **A disposable VM per job, started by an operator.** It isolates better, but it isn't
  always online and needs manual admission.
