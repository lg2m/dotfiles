---
title: Runbook
description: Day-to-day operation. Switch, update, deploy, add hosts, manage secrets and recover.
---

Every command runs from the repo root. `just` with no arguments lists all
recipes.

| I want to... | Page |
|--------------|------|
| apply changes, update, roll back, clean up | this page |
| deploy to mimir (or another host) from here | [Remote deploy](remote-deploy.md) |
| add a NixOS machine | [Add a NixOS host](add-host-nixos.md) |
| add a Mac | [Add a Mac](add-host-darwin.md) |
| add a Linux machine where I only own `~` | [Add a Home Manager host](add-host-home.md) |
| add, edit or rotate secrets, or enrol a host in sops | [Secrets](secrets.md) |
| operate the CI runners on mimir (Waypoint, lg2m) | [CI runners](ci-runners.md) |
| start a project with its own dev environment | [Start a project](new-project.md) |
| recover from a broken system | [Recovery](recovery.md) |

## One-time setup on a workstation

```sh
git clone git@github.com:lg2m/dotfiles.git ~/Development/repos/github.com/lg2m/dotfiles
cd ~/Development/repos/github.com/lg2m/dotfiles
direnv allow          # or: nix develop  (just, nh, dix, nom, sops, age, ssh-to-age)
```

You only need the sops admin key to *edit* secrets. Restore it from the 1Password item
"dotfiles sops admin age key":

```sh
mkdir -p ~/.config/sops/age && chmod 700 ~/.config/sops/age
$EDITOR ~/.config/sops/age/keys.txt && chmod 600 ~/.config/sops/age/keys.txt
just my-age           # must print the &admin recipient in .sops.yaml
```

## Daily loop

```sh
$EDITOR hosts/thor/home.nix     # change something
just diff                       # what changes vs. the running system (dix)
just switch                     # build and activate (nixos, darwin or home, from the inventory)
```

For risky system changes on NixOS:

```sh
just test       # activate now without making it the boot default; a reboot reverts it
just switch     # happy? make it permanent
just boot       # or: make it the boot default without activating now
```

## Before committing

```sh
just fmt        # format
just ci         # what CI runs: evaluate every host, plus the cheap checks
just check      # everything, including full builds and VM tests
```

For a pure refactor, prove nothing changed
([ADR 0009](../adr/0009-zero-diff-refactors.md)):

```sh
just drvs > /tmp/before.txt
# refactor
just drvs | diff /tmp/before.txt - && echo zero-diff
```

CI runs `just ci` on every push to `main` and on every pull request
([Checks and CI](../design/checks.md)).

## Updating

```sh
just update                 # all inputs
just update nixpkgs         # one input
just diff && just switch    # review, then apply
just deploy mimir           # roll out to the other hosts
git commit -am "chore: update flake inputs"
```

CI also does this weekly: `.github/workflows/update.yml` updates the lock
file on Mondays, runs `just ci` on it, and opens a pull request titled
`chore: update flake inputs`. Merge it, then `git pull && just diff && just switch`.
The workflow needs the repository setting *Settings → Actions → General →
Allow GitHub Actions to create and approve pull requests*. If `just ci` fails
on the new lock file, the run is red and no pull request opens.

If an update breaks a build, revert the lock file (`git checkout flake.lock`)
and update inputs one at a time to find the culprit. When yazi changes
version, update the `yazi-schemas` pin in `flake.nix` to match.

## Building another host

```sh
just build mimir            # build only, no activation
just diff mimir             # vs. the same host at git HEAD
```

## Rolling back

```sh
just rollback               # previous generation (NixOS, darwin or Home Manager)
```

For anything worse, see [Recovery](recovery.md).

## Cleaning up

`nh clean` runs weekly on NixOS, keeping 5 generations and anything from the last 7 days. It always keeps each project's newest `.direnv` dev shell (`--keep-one`), so an idle project doesn't rebuild its shell on the next `cd`. To clean up manually:

```sh
just gc                     # keep 5, 7d
just gc 3 3d
```

## Where to change things

| Change | File |
|--------|------|
| A package for one machine | `hosts/<host>/home.nix` → `home.packages` |
| A package for a class of machines | `profiles/home/{base,dev,gui,docker}.nix` |
| Toggle a tool | `hosts/<host>/home.nix`, for example `my.ai.oai.codex.enable` |
| A new reusable tool with config | a new module, `modules/home/common/<name>.nix` ([Writing modules](../design/modules.md)) |
| Monitor layout, Hyprland app binds | `hosts/<host>/home.nix` → `my.hyprland.{monitors,binds}` |
| Colours, fonts, gaps | `my.theme` in a host or profile |
| Who may SSH where | `inventory.nix` → `sshFrom` |
| Git name and email | `users/zmeyer/default.nix` |
| Pin or patch a package | `pkgs/by-name/<name>/package.nix` |
