---
title: "0013. CI runners on mimir: org-wide for Waypoint, per-repository for lg2m"
description: mimir hosts persistent GitHub Actions runners for every Waypoint-Interactive repository and for selected lg2m repositories; whoever can run workflows there is trusted with mimir.
---

- Date: 2026-10-20, revised 2026-12-02

## Context

mimir is an always-on box with spare capacity. Two GitHub owners want CI on it:

- **Waypoint-Interactive**, an organization. Organizations can register a
  runner once and share it with every repository.
- **lg2m**, a personal account. GitHub has no account-wide runners. A personal
  account's runners are registered per repository.

The earlier veyr-lang runners had stopped working (GitHub deleted their
registrations after they went offline) and are no longer needed.

## Decision

**Waypoint-Interactive: two persistent organization runners** through the
standard `services.github-runners` module (`hosts/mimir/waypoint-runner.nix`):

| Runner | Unit | Label | Limits |
|--------|------|-------|--------|
| `mimir-waypoint` | `github-runner-waypoint-mimir` | `waypoint-trusted` (fast checks) | 4 CPUs, 8 GiB |
| `mimir-waypoint-full` | `github-runner-waypoint-mimir-full` | `waypoint-full` (full qualification) | 4 CPUs, 10 GiB |

- They're available to **every repository in the organization**: the runner group
  allows all repositories and all workflows.
- Separate services keep a long full run from blocking the fast queue.
- Each runner has a dedicated system user with Docker access.
- The workspace (`/var/lib/<name>-work`) and a persistent CI state directory
  (`IDLE_CI_STATE_DIR`) live outside the registration state, so neither
  re-registration nor workspace cleaning deletes the other.

**lg2m: one runner per repository**, generated from the `lg2mRepos` list in
`hosts/mimir/github-runners.nix`. The list is empty today. Adding a repository is a
one-line change.

- lg2m repositories are public. Before one is added, its *Require approval for
  all external contributors* Actions setting must be on, so a fork's pull
  request can't run on mimir without review.

**Both:**

- Every runner shares the `github-runners` slice (8 CPUs, 20 GiB in total).
- Tokens are files read at runtime ([0006](0006-secrets.md)): the sops keys
  `github-runner/waypoint` and `github-runner/lg2m`. Until mimir is enrolled,
  Waypoint falls back to `/etc/idle-ci/github-token`. lg2m runners require sops.
- NixOS owns runner updates; self-update is off.

## Consequences

- Any Waypoint repository can opt in by selecting a label. Nothing on mimir changes.
- **Docker access is effectively root on mimir.** Everyone who can push a
  workflow to a Waypoint repository (or an approved lg2m repository) is trusted
  with the machine. These runners aren't an isolation boundary. No deployment or
  production credentials are supplied, and untrusted code needs isolated or
  GitHub-hosted runners.
- Widening this access was a deliberate choice. The earlier restriction (one
  repository, one workflow on `main`) can be restored in the runner group
  settings without a deploy.
- `tests/waypoint-runner-workspace.nix` (a flake check) boots VMs to prove the
  workspace layout survives restarts and registration cleanup.

## Alternatives considered

- **Move lg2m repositories into an organization** to get one shared runner. That's
  more GitHub admin than a list of repositories is worth today.
- **A disposable VM per job, started by an operator.** It isolates better, but it isn't
  always online and needs manual admission.
- **Ephemeral runners with autoscaling** (actions-runner-controller). Those suit
  Kubernetes, not a single always-on box.
