---
title: Waypoint runners
description: Operate the two persistent Waypoint-Interactive GitHub Actions runners on mimir.
---

For the design and its trust boundary, see [ADR 0013](../adr/0013-waypoint-runner.md).
The configuration is `hosts/mimir/waypoint-runner.nix`, and the tokens are wired in
`hosts/mimir/runner-tokens.nix`.

| Runner | Unit | Label | Limits | Workspace | CI state |
|--------|------|-------|--------|-----------|----------|
| `mimir-waypoint` | `github-runner-waypoint-mimir` | `waypoint-trusted` | 4 CPUs, 8 GiB | `/var/lib/waypoint-runner-work` | `/var/lib/waypoint-runner-work-ci-state` |
| `mimir-waypoint-full` | `github-runner-waypoint-mimir-full` | `waypoint-full` | 4 CPUs, 10 GiB | `/var/lib/waypoint-runner-full-work` | `/var/lib/waypoint-runner-full-work-ci-state` |

Both run one job at a time and stay online (Idle) between jobs. Together they're
capped at 18 GiB, inside the 20 GiB `github-runners` slice they share with the
veyr-lang runners. Registration state lives in `/var/lib/github-runner/<unit name>`.

## Token

The runners accept a fine-grained personal access token or a registration token.

- **Fine-grained token (preferred):** the resource owner is Waypoint-Interactive,
  with the organization permission *Self-hosted runners: Read and write*. It
  allows unattended re-registration until it expires. A repository-only
  Administration token can't register an organization runner.
- **Registration token:** from the organization's *New self-hosted runner*
  page. It expires after one hour.

Where it lives:

- after mimir is enrolled in sops: `github-runner.waypoint` in
  `secrets/hosts/mimir.yaml` ([Secrets](secrets.md#mimir-runner-tokens)),
- until then: `/etc/idle-ci/github-token`, owned by root with mode 0600.

To replace an expired token, update it in sops (or the file) and deploy, or
`systemctl restart` both units.

## GitHub organization settings

These are set outside this repo and are the real access boundary:

- **Settings → Actions → Runner groups → `waypoint-ci`**: both runners are in
  this group, not in Default.
  - Repository access: selected repositories, `idle` only.
  - Workflow access: selected workflows, exactly
    `Waypoint-Interactive/idle/.github/workflows/ci.yml@refs/heads/main`.
- Workflows opt in by label: fast checks use
  `[self-hosted, Linux, X64, waypoint-trusted]`, and full qualification uses
  `[self-hosted, Linux, X64, waypoint-full]`. The CI policy itself (timings,
  the `full-ci` label, merge gates) is documented in the application repository.

Docker access is effectively root on mimir. Only reviewed, trusted workflows
may run here, and no deployment or production credentials are supplied.

## Deploy changes

Use the normal deploy from a workstation:

```sh
just deploy-test mimir
ssh mimir systemctl status github-runner-waypoint-mimir github-runner-waypoint-mimir-full
just deploy mimir
```

Then confirm that both runners are Idle at
<https://github.com/organizations/Waypoint-Interactive/settings/actions/runners>.

## Maintenance

- **Runner updates** come from nixpkgs through normal flake updates. Self-update is
  disabled. GitHub rejects runner versions that are too old, so don't let mimir
  fall far behind.
- **The runner disappeared from GitHub** (the registration was deleted): read the unit's
  journal first (`journalctl -u github-runner-waypoint-mimir -n 100`). The
  module registers again on start if the token is valid. Never touch the veyr-lang
  runners' state.
- **Workspaces** are cleaned when the service starts. They aren't fresh VMs.
- **CI state directories** hold ownership receipts that let a restarted job
  clean up after a killed one. Never delete them to make a job pass. Reconcile
  the resources it owns using the application's CI procedure.

## Why the layout looks like this

- The workspace isn't nested inside the registration state. The upstream module
  clears that state when it re-registers, and systemd needs the workspace to exist
  before it sets up mount namespaces. A separate `StateDirectory` creates it
  first.
- `PrivateTmp` is off, and `/tmp` and `/var/tmp` are explicitly writable, so
  Docker bind mounts and `nix develop` see the same paths as the host. Without
  the explicit `ReadWritePaths`, `ProtectSystem = strict` makes `nix develop`
  fail with a read-only file system error.

The `waypoint-runner-workspace` flake check (`tests/waypoint-runner-workspace.nix`)
covers all of this with a stub `Runner.Listener` and no real token. It runs
three VMs:

- the old nested layout, which fails with `226/NAMESPACE`,
- the layout without `ReadWritePaths`, which fails with a read-only file system,
- the fixed layout, which starts, survives restarts and registration cleanup, and
  keeps CI receipts while it clears workspace files.

Run it on its own with:

```sh
nix build -L .#checks.x86_64-linux.waypoint-runner-workspace
```
