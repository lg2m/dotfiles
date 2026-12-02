---
title: CI runners
description: Operate the GitHub Actions runners on mimir. Waypoint-Interactive gets organization runners; lg2m gets per-repository runners.
---

For the design and its trust boundary, see [ADR 0013](../adr/0013-ci-runners.md).

| Owner | Scope | Config | Token (sops key, fallback) |
|-------|-------|--------|----------------------------|
| Waypoint-Interactive | every repository in the organization | `hosts/mimir/waypoint-runner.nix` | `github-runner/waypoint`, falling back to `/etc/idle-ci/github-token` |
| lg2m | each repository in `lg2mRepos` (none yet) | `hosts/mimir/github-runners.nix` | `github-runner/lg2m`; no fallback |

All runners share the `github-runners` slice (8 CPUs, 20 GiB in total, defined in
`hosts/mimir/github-runners.nix`). Registration state lives in
`/var/lib/github-runner/<unit name>`.

## Waypoint-Interactive runners

| Runner | Unit | Label | Limits | Workspace | CI state |
|--------|------|-------|--------|-----------|----------|
| `mimir-waypoint` | `github-runner-waypoint-mimir` | `waypoint-trusted` | 4 CPUs, 8 GiB | `/var/lib/waypoint-runner-work` | `/var/lib/waypoint-runner-work-ci-state` |
| `mimir-waypoint-full` | `github-runner-waypoint-mimir-full` | `waypoint-full` | 4 CPUs, 10 GiB | `/var/lib/waypoint-runner-full-work` | `/var/lib/waypoint-runner-full-work-ci-state` |

Each runs one job at a time and stays online (Idle) between jobs.

### Organization settings

These are set on GitHub, not in this repo:

- **Settings → Actions → Runner groups → `waypoint-ci`**: both runners are in this
  group.
  - Repository access: **all repositories**.
  - Workflow access: **all workflows**.
  - Public repositories: leave this off. If you turn it on, also require approval
    for fork pull requests on those repositories.
- Workflows opt in by label:
  `runs-on: [self-hosted, Linux, X64, waypoint-trusted]` for fast checks, and
  `[self-hosted, Linux, X64, waypoint-full]` for full qualification.

Anyone who can push a workflow to an organization repository can run code on
mimir as a Docker user, which is effectively root. Don't supply deployment or
production credentials through these runners.

## lg2m runners

lg2m is a personal account, so GitHub only offers per-repository runners. Each
repository in `lg2mRepos` gets a runner `mimir-lg2m-<repo>` (unit
`github-runner-lg2m-<repo>`, labels `mimir`, `nixos`, `lg2m`, 4 CPUs, 4 GiB).
These runners have no Docker access.

### Add an lg2m repository

1. On GitHub, in the repository, go to **Settings → Actions → General → Fork pull
   request workflows** and choose *Require approval for all external
   contributors*. The repositories are public, so without this a fork's pull
   request runs on mimir.
2. If `github-runner.lg2m` isn't in `secrets/hosts/mimir.yaml` yet, create a
   fine-grained token with resource owner **lg2m**, access to the selected
   repositories, and the repository permission *Administration: Read and write*. Add it
   with `just secrets-edit secrets/hosts/mimir.yaml`. When you add a repository later,
   extend the token's repository list too.
3. Add the repository name to `lg2mRepos` in `hosts/mimir/github-runners.nix`.
4. `just deploy-test mimir`, check that the runner shows as Idle under the
   repository's **Settings → Actions → Runners**, then `just deploy mimir`.
5. In the repository's workflow, use `runs-on: [self-hosted, lg2m]`.

The build fails with a clear message if `lg2mRepos` isn't empty and mimir
has no secrets file.

## Tokens

The runners accept a fine-grained personal access token or a registration token:

- **A fine-grained token (preferred)** allows unattended re-registration until it
  expires. For Waypoint, the resource owner is Waypoint-Interactive with the
  organization permission *Self-hosted runners: Read and write*. For lg2m, see above.
- **A registration token** comes from the *New self-hosted runner* page and expires
  after one hour.

To replace a token, run `just secrets-edit secrets/hosts/mimir.yaml` and then
`just deploy mimir`. The runners restart by themselves. Before mimir is enrolled,
replace `/etc/idle-ci/github-token` and restart both Waypoint units instead.

## Deploy changes

```sh
just deploy-test mimir
ssh mimir systemctl status 'github-runner-*'
just deploy mimir
```

Then check that the runners show as Idle on GitHub:
<https://github.com/organizations/Waypoint-Interactive/settings/actions/runners>,
and each lg2m repository's **Settings → Actions → Runners**.

## Maintenance

- **Runner updates** come from nixpkgs through normal flake updates. Self-update is
  disabled. GitHub rejects runner versions that are too old, so don't let mimir
  fall far behind.
- **Any runner config change re-registers it.** The module wipes the runner's local
  state when its config changes, then registers again with `--replace`, which
  takes over the existing name on GitHub. A valid token is therefore needed for
  every deploy that touches a runner.
- **A runner disappeared from GitHub**: GitHub deletes the registrations of runners
  that stay offline too long. With a valid token, restarting the unit registers it
  again. If it keeps failing with *"registration has been deleted"*, stop the unit,
  remove `/var/lib/github-runner/<unit>/.runner` and `.credentials*`, and start it
  again.
- **Removing a runner** from this config leaves its state on disk. Delete
  `/var/lib/github-runner/<unit>` and `/var/log/github-runner/<unit>` (and their
  targets under `/var/lib/private/github-runner/` or `/var/log/private/github-runner/`),
  and remove the runner on GitHub if it's still listed.
- **Waypoint workspaces** are cleaned when the service starts. They aren't fresh VMs.
- **Waypoint CI state directories** hold ownership receipts that let a restarted
  job clean up after a killed one. Never delete them to make a job pass. Reconcile
  the resources the job owns using the application's CI procedure.

## Why the Waypoint layout looks like this

- The workspace isn't nested inside the registration state. The upstream module
  clears that state when it re-registers, and systemd needs the workspace to exist
  before it sets up mount namespaces. A separate `StateDirectory` creates it first.
- `PrivateTmp` is off, and `/tmp` and `/var/tmp` are explicitly writable, so
  Docker bind mounts and `nix develop` see the same paths as the host. Without
  the explicit `ReadWritePaths`, `ProtectSystem = strict` makes `nix develop` fail
  with a read-only file system error.

The `waypoint-runner-workspace` flake check (`tests/waypoint-runner-workspace.nix`)
covers this with a stub `Runner.Listener` and no real token. It runs three VMs:

- the old nested layout, which fails with `226/NAMESPACE`,
- the layout without `ReadWritePaths`, which fails with a read-only file system,
- the fixed layout, which starts, survives restarts and registration cleanup, and
  keeps CI receipts while it clears workspace files.

Run it on its own with:

```sh
nix build -L .#checks.x86_64-linux.waypoint-runner-workspace
```
