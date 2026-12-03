---
title: Checks and CI
description: What just check, just ci and the GitHub workflow verify.
---

## Commands

| Command | Runs | Use it |
|---------|------|--------|
| `nix fmt` / `just fmt` | treefmt: nixfmt, deadnix, statix, shfmt, shellcheck | before every commit |
| `just ci` | evaluates every output for every system (darwin included), then builds the light checks (`.#ci`) | quick local check; identical to CI |
| `just check` | `nix flake check`: builds everything for this system, including full closures and VM tests | before `just switch` or `just deploy` |
| `just drvs` | prints every host's derivation path | before and after a refactor ([ADR 0009](../adr/0009-zero-diff-refactors.md)) |
| `just diff <host>` | dix package diff vs. the running system (or git `HEAD` for another host) | reviewing a behavioural change |

## Flake checks

All checks live in `flake/checks.nix`. `x86_64-linux` is the only system with hosts
today, so on a Mac only `treefmt` runs.

| Check | What it proves | In CI |
|-------|----------------|-------|
| `treefmt` | the tree is formatted and lint-clean | yes |
| `nixos-<host>` | the NixOS system builds | evaluated only |
| `home-<user>-<host>` | the standalone Home Manager generation builds | evaluated only |
| `darwin-<host>` | the darwin system builds (on darwin) | – |
| `hyprland-<host>-<user>` | Hyprland accepts the generated `hyprland.lua` | yes |
| `yazi-<host>-<user>` | the yazi TOML and flavor match the upstream schemas | yes |
| `eval-darwin-template` | `templates/darwin` evaluates as an aarch64-darwin host, with and without `my.core.determinateNix` | yes |
| `eval-nixos-template` | `templates/nixos` evaluates as an x86_64-linux host | yes |
| `justfile` | every shebang recipe in the `justfile` is valid bash | yes |
| `waypoint-runner-workspace` | VM test: the Waypoint runner workspace survives restarts and cleanup | – |

"Evaluated only" means CI computes the derivation, which catches every option,
type and assertion error, but doesn't build the closure.

## CI

`.github/workflows/check.yml` runs on pushes to `main`, on pull requests and on manual
dispatch. It runs on `ubuntu-24.04` with Nix and the Magic Nix Cache, and runs
`nix develop --command just ci`. See [ADR 0008](../adr/0008-tooling-and-ci.md)
for why it doesn't build full closures or use mimir's runners.

To reproduce a CI failure locally, run `just ci`.

## Adding a check

- **A generated app config** with a validator: add a per-user check next to
  `hyprlandConfigs` / `yaziConfigs`, filtered on the app's `enable`.
- **A VM test:** add `tests/<name>.nix` (a `pkgs.testers.runNixOSTest`) and
  register it in `heavy`.

`flake/checks.nix` sorts checks into two sets. `light` runs in CI: `just ci`
builds `.#ci`, which is every light check plus `treefmt`. `heavy` (system
closures and VM tests) runs only in `just check`. To put a check in CI, add it
to `light`.
