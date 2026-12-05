---
title: CI runners
description: Operate the GitHub Actions runners on mimir. Every organization and lg2m repository gets the same small and large runner.
---

For the design and its trust boundary, see [ADR 0013](../adr/0013-ci-runners.md).
Everything is in `hosts/mimir/github-runners.nix`.

| Scope | Registered at | Token (sops key) |
|-------|---------------|------------------|
| `waypoint` | <https://github.com/Waypoint-Interactive> (every repository in the organization) | `github-runner/waypoint` |
| `major-engineering` | <https://github.com/major-engineering> (every repository in the organization) | `github-runner/major-engineering` |
| `lg2m-<repo>` | each repository in `lg2mRepos` (none yet) | `github-runner/lg2m` |

## The runners

Each scope gets two runners:

| Size | Unit (on mimir) | Name on GitHub | Labels | Limits | User |
|------|------|-------------|--------|--------|------|
| small | `github-runner-<scope>-small` | `mimir-small` | `mimir`, `nixos`, `mimir-small` | 4 CPUs, 8 GiB | `ci-<token>-small` |
| large | `github-runner-<scope>-large` | `mimir-large` | `mimir`, `nixos`, `mimir-large` | 8 CPUs, 12 GiB | `ci-<token>-large` |

- Each runner runs one job at a time and stays online (Idle) between jobs.
- Every runner user is in the `docker` group.
- Paths per unit:
  - registration state: `/var/lib/github-runner/<unit>`
  - workspace: `/var/lib/github-runner-work/<unit>`
  - CI state (`IDLE_CI_STATE_DIR`): `/var/lib/github-runner-ci-state/<unit>`

All runners share the `github-runners` slice: 12 CPUs and 22 GiB in total, which
is less than the per-runner limits added up.

In workflows, use the small runner by default and the large one for heavy tests:

```yaml
runs-on: [self-hosted, Linux, X64, mimir-small]
runs-on: [self-hosted, Linux, X64, mimir-large]
```

Anyone who can push a workflow to a covered repository can run code on mimir as
a Docker user, which is effectively root. Don't supply deployment or production
credentials through these runners.

## Add an organization

1. Create a fine-grained token (see [Tokens](#tokens)).
2. Add it with `just secrets-edit secrets/hosts/mimir.yaml`, under
   `github-runner.<token>`.
3. Add an entry to `scopes` in `hosts/mimir/github-runners.nix`:

   ```nix
   acme = {
     url = "https://github.com/acme-org";
     token = "acme";
   };
   ```

   Keep `token` short: it names the users `ci-<token>-<size>`, which must fit
   in 32 characters.
4. `just deploy-test mimir`. Check that both runners show as Idle at
   `https://github.com/organizations/<org>/settings/actions/runners`, then
   run `just deploy mimir`.
5. In the organization's **Settings → Actions → Runner groups**, choose which
   repositories and workflows may use the runners. Leave public repositories off
   unless each one requires approval for fork pull requests.

## Add an lg2m repository

1. On GitHub, in the repository, go to **Settings → Actions → General → Fork pull
   request workflows** and choose *Require approval for all external
   contributors*. The repositories are public, so without this a fork's pull
   request runs on mimir.
2. If `github-runner.lg2m` isn't in `secrets/hosts/mimir.yaml` yet, create a
   fine-grained token with resource owner **lg2m**, access to the selected
   repositories, and the repository permission *Administration: Read and write*.
   Add it with `just secrets-edit secrets/hosts/mimir.yaml`. When you add a
   repository later, extend the token's repository list too.
3. Add the repository name to `lg2mRepos` in `hosts/mimir/github-runners.nix`.
4. `just deploy-test mimir`. Check that both runners show as Idle under the
   repository's **Settings → Actions → Runners**, then run `just deploy mimir`.

## Tokens

The runners accept a fine-grained personal access token or a registration token:

- **A fine-grained token (preferred)** allows unattended re-registration until it
  expires. For an organization, create it with resource owner set to the
  organization and the organization permission *Self-hosted runners: Read and
  write*:
  `https://github.com/settings/personal-access-tokens/new?name=mimir-<org>-runners&target_name=<org>&expires_in=366&organization_self_hosted_runners=write`.
  For lg2m, see above.
- **A registration token** comes from the *New self-hosted runner* page and expires
  after one hour.

To replace a token, run `just secrets-edit secrets/hosts/mimir.yaml` and then
`just deploy mimir`. The runners restart by themselves.

## Deploy changes

```sh
just deploy-test mimir
ssh mimir systemctl status 'github-runner-*'
just deploy mimir
```

Then check that the runners show as Idle on GitHub, under each organization's
**Settings → Actions → Runners** and each lg2m repository's
**Settings → Actions → Runners**.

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
- **Removing or renaming a runner** leaves its old state on disk and its old
  registration on GitHub. Delete `/var/lib/github-runner/<unit>`,
  `/var/log/github-runner/<unit>` (and their targets under
  `/var/lib/private/github-runner/` or `/var/log/private/github-runner/`), its
  workspace and CI state directories, and remove the runner on GitHub if it's
  still listed. Deleting the CI state is only safe once nothing it owns is still
  running.
- **Workspaces** are cleaned when the service starts. They aren't fresh VMs.
- **CI state directories** hold ownership receipts that let a restarted job clean
  up after a killed one. Never delete them to make a job pass. Reconcile the
  resources the job owns using the application's CI procedure.

## Why the layout looks like this

- The workspace isn't nested inside the registration state. The upstream module
  clears that state when it re-registers, and systemd needs the workspace to exist
  before it sets up mount namespaces. A separate `StateDirectory` creates it first.
- `PrivateTmp` is off, and `/tmp` and `/var/tmp` are explicitly writable, so
  Docker bind mounts and `nix develop` see the same paths as the host. Without
  the explicit `ReadWritePaths`, `ProtectSystem = strict` makes `nix develop` fail
  with a read-only file system error.

The `github-runner-workspace` flake check (`tests/github-runner-workspace.nix`)
imports `hosts/mimir/github-runners.nix` and covers this with a stub
`Runner.Listener`, a stub `sops.secrets` and no real token. It runs three VMs:

- the old nested layout, which fails with `226/NAMESPACE`,
- the layout without `ReadWritePaths`, which fails with a read-only file system,
- the fixed layout, which starts, survives restarts and registration cleanup, and
  keeps CI receipts while it clears workspace files.

Run it on its own with:

```sh
nix build -L .#checks.x86_64-linux.github-runner-workspace
```
