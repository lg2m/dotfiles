---
title: Architecture
description: How inventory.nix becomes NixOS, nix-darwin and Home Manager configurations.
---

The *why* behind each choice is in the [decisions](../adr/index.md).

## Layers

```text
inventory.nix          facts: which machines exist, platform, user, keys, deploy target
      │
      ▼
lib/default.nix        builders: mkNixos / mkDarwin / mkHome
      │                  • picks the module libraries for the platform
      │                  • sets hostName, overlays, Home Manager, specialArgs
      ▼
hosts/<name>/          choices: which profiles, plus per-machine deltas
      │ imports
      ▼
profiles/**            opinionated bundles (mkDefault only)
      │ set options on
      ▼
modules/**             option-gated building blocks under my.* (inert until enabled)
```

`flake/hosts.nix` exposes the builders' output as `nixosConfigurations`,
`darwinConfigurations` and `homeConfigurations`. No host is named in
`flake.nix` or `flake/`.

## Directory map

| Path | Contents | Used by |
|------|----------|---------|
| `flake.nix` | inputs and the flake-parts module list | – |
| `flake/` | flake-parts modules: `hosts`, `packages`, `templates`, `treefmt`, `devshell`, `checks` | `flake.nix` |
| `lib/` | the builders (`mkNixos`, `mkDarwin`, `mkHome`) and the nixpkgs policy (`overlay`, `pkgsFor`) | `flake/hosts.nix`, `flake/packages.nix`, `flake/checks.nix` |
| `inventory.nix` | host facts (pure data), validated by `lib/` | `lib/`, modules (`inventory`, `host` args), `justfile` |
| `hosts/<name>/default.nix` | system config for a NixOS or darwin host | `lib/` |
| `hosts/<name>/home.nix` | Home Manager config for that host | `lib/` |
| `templates/{nixos,darwin}/` | skeletons to copy when adding a host; both are evaluated by checks | you, `flake/checks.nix` |
| `templates/project/<name>/` | per-project dev environments for `nix flake init -t` | `flake/templates.nix` |
| `users/<name>/` | identity (`default.nix`) and per-platform account modules | hosts |
| `profiles/nixos/` | `base`, `workstation`, `quiet-boot`, `docker`, `always-on`, `gaming` | hosts |
| `profiles/darwin/` | `base` | hosts |
| `profiles/home/` | `base` (shell), `dev`, `gui`, `docker` | host `home.nix` |
| `profiles/desktop/<de>/` | desktop pairs: `nixos.nix` + `home.nix` | hosts |
| `modules/common/` | system modules for NixOS **and** darwin | `lib/` (system hosts) |
| `modules/nixos/` | NixOS-only system modules | `lib/` (NixOS) |
| `modules/darwin/` | darwin-only system modules | `lib/` (darwin) |
| `modules/home/common/` | Home Manager modules for any OS | `lib/` (all) |
| `modules/home/linux/` | Home Manager modules for Linux | `lib/` (Linux) |
| `modules/home/darwin/` | Home Manager modules for macOS | `lib/` (darwin) |
| `overlays/default.nix` | the one overlay: `pkgs/by-name` plus flake-input packages | `lib/`, `flake/packages.nix` |
| `pkgs/by-name/<name>/package.nix` | our packages, auto-discovered as `pkgs.<name>` | overlay |
| `secrets/` | sops-encrypted YAML, one file per host | `my.secrets` modules |
| `.sops.yaml` | who can decrypt which secrets file | `sops` CLI |
| `tests/` | NixOS VM tests | `flake/checks.nix` |
| `.github/workflows/` | CI | GitHub Actions |
| `justfile` | the command surface | you, CI |
| `scripts/` | one-off imperative scripts (disk setup) | you |
| `wallpapers/` | wallpaper collection | desktop profiles |

## What a host build contains

For `kind = "nixos"` (`mkNixos`):

1. `hosts/<name>/default.nix`, and everything it imports (user, profiles, hardware)
2. every module in `modules/nixos/` and `modules/common/` (inert unless enabled)
3. `networking.hostName = <name>`, the overlay and `allowUnfree`
4. Home Manager as a NixOS module, with `useGlobalPkgs = true` and
   `backupFileExtension = "hm-backup"` (an unmanaged file in the way is moved
   aside to `<name>.hm-backup`; if that backup already exists the activation
   still fails, so delete old backups), loading
   `hosts/<name>/home.nix` plus `modules/home/{common,linux}`

`kind = "darwin"` (`mkDarwin`) is the same, with `modules/darwin/` and
`modules/home/darwin/`.

`kind = "home"` (`mkHome`) is standalone Home Manager: `hosts/<name>/home.nix`
plus the Home Manager module library, with its own `pkgs`. It's exposed as
`homeConfigurations."<user>@<host>"`.

## Arguments available to every module

| Arg | Value |
|-----|-------|
| `inputs` | flake inputs, including `self` |
| `inventory` | all of `inventory.nix` |
| `host` | this machine's inventory entry |
| `hostName` | this machine's name |

For the primary user, read `config.my.core.username` (system) or
`config.home.username` (Home Manager) rather than `host.user`.

## Cross-host data flow

`inventory.nix` drives everything that must agree across machines:

| Fact | Consumed by | Result |
|------|-------------|--------|
| `sshFrom` + `userKey` | `users/zmeyer/nixos.nix` | `authorized_keys` on the target |
| `sshFrom` + `userKeyFile` | `modules/home/common/ssh.nix` | `Host <target>` blocks on the source |
| `hostKey` | `.sops.yaml` (by hand, with `just host-age`) | who can decrypt the host's secrets |
| `deploy.target` | `justfile` | `just deploy <host>` |
| `kind` | `lib/`, `justfile` | which builder and which switch command |

## Packages and the overlay

`overlays/default.nix` is applied to every host. `lib/` defines the nixpkgs
policy once (the overlay and `allowUnfree`) and uses it for system hosts,
standalone Home Manager and the flake's own `perSystem` packages. Each
`pkgs/by-name/<name>/package.nix` becomes `pkgs.<name>`. If `<name>` already
exists in nixpkgs, the package receives the nixpkgs version as an argument
under the same name, so `{ foo, ... }: foo.overrideAttrs ...` doesn't recurse.
Packages from flake inputs (`nix-index-with-db` and `comma-with-db`, from
`nix-index-database`; `rex-rune`, from `rex-rune`) are re-exported here, so
modules don't read `inputs` for packages. `nix build .#<name>` builds any
local package.

## Module load order

The module system orders list options (such as `home.packages`) by import
position. `lib/` builds one flat Home Manager module list, the host's
`home.nix` followed by the library sorted by file name, and uses it for both
integrated and standalone Home Manager. Moving a module between `common/` and
`linux/` therefore doesn't reorder packages. Changing the shape of that list
in `lib/` reorders lists. That's harmless, but it breaks a zero-diff refactor
([ADR 0009](../adr/0009-zero-diff-refactors.md)).
