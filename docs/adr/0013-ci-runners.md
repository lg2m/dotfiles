---
title: "0013. CI runners on mimir: the same small and large runner for every scope"
description: mimir hosts identical persistent small and large GitHub Actions runners for each organization and selected lg2m repositories; whoever can run workflows there is trusted with mimir.
---

- Date: 2026-10-20, revised 2026-12-04

## Context

mimir is an always-on box with spare capacity (16 threads, 28 GiB). Several GitHub
owners want CI on it:

- **Waypoint-Interactive**, an organization. Organizations can register a
  runner once and share it with every repository.
- **lg2m**, a personal account. GitHub has no account-wide runners. A personal
  account's runners are registered per repository.

Most jobs are quick checks, and a few are heavy test suites. Runners that differ
per owner mean every owner's workflows need their own labels and their own
mental model.

## Decision

**Every scope gets the same two persistent runners**, generated from one table in
`hosts/mimir/github-runners.nix`. A scope is an organization URL, or one
repository for lg2m.

| Size | Unit | Runner name | Label | Limits |
|------|------|-------------|-------|--------|
| small | `github-runner-<scope>-small` | `mimir-<scope>-small` | `mimir-small` | 4 CPUs, 8 GiB |
| large | `github-runner-<scope>-large` | `mimir-<scope>-large` | `mimir-large` | 8 CPUs, 12 GiB |

- Workflows use the small runner by default and the large one for heavy tests.
  Separate services keep a long large job from blocking the small queue.
- Every runner has Docker access through a dedicated system user,
  `ci-<token>-<size>`.
- The workspace (`/var/lib/github-runner-work/<unit>`) and a persistent CI state
  directory (`/var/lib/github-runner-ci-state/<unit>`, exported as
  `IDLE_CI_STATE_DIR`) live outside the registration state, so neither
  re-registration nor workspace cleaning deletes the other.
- Adding an organization is one entry in `scopes` and one sops key. Adding an lg2m
  repository is one entry in `lg2mRepos`.
- lg2m repositories are public. Before one is added, its *Require approval for
  all external contributors* Actions setting must be on, so a fork's pull
  request can't run on mimir without review.
- Every runner shares the `github-runners` slice (12 CPUs, 22 GiB in total). The
  per-runner limits add up to more than that, so busy runners compete for the
  slice instead of starving the desktop and the opencode server.
- Tokens are files read at runtime ([0006](0006-secrets.md)): the sops key
  `github-runner/<token>`, one per organization and one for lg2m.
- NixOS owns runner updates; self-update is off.

## Consequences

- A workflow's `runs-on` is the same in every owner's repositories.
- Any repository in an organization can opt in by selecting a label. Nothing on
  mimir changes.
- **Docker access is effectively root on mimir.** Everyone who can push a
  workflow to an organization repository (or an approved lg2m repository) is
  trusted with the machine. These runners aren't an isolation boundary. No
  deployment or production credentials are supplied, and untrusted code needs
  isolated or GitHub-hosted runners.
- Repository and workflow access is set in each organization's runner group, on
  GitHub, and can be narrowed without a deploy.
- `tests/github-runner-workspace.nix` (a flake check) boots VMs to prove the
  workspace layout survives restarts and registration cleanup.

## Alternatives considered

- **Different runners per owner** (the earlier Waypoint fast/full pair and
  Docker-less lg2m runners). Every owner then needs its own labels and limits,
  and the config needs one file per owner.
- **Move lg2m repositories into an organization** to get one shared runner. That's
  more GitHub admin than a list of repositories is worth today.
- **A disposable VM per job, started by an operator.** It isolates better, but it isn't
  always online and needs manual admission.
- **Ephemeral runners with autoscaling** (actions-runner-controller). Those suit
  Kubernetes, not a single always-on box.
