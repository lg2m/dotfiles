---
title: Writing modules
description: Where code goes, and the shape of modules, profiles, hosts and packages.
---

Follow these rules unless a [decision](../adr/index.md) says otherwise.

## Where does it go?

```text
Is it a fact about a machine that other machines need?  → inventory.nix
Is it true for exactly one machine?                     → hosts/<name>/
Is it about who the user is (name, email, groups)?      → users/<name>/
Is it an opinion shared by a class of machines?         → profiles/
Is it a reusable capability with knobs?                 → modules/
Is it a package we build, pin or patch?                 → pkgs/by-name/<name>/package.nix
Is it a language toolchain (node, rust, zig)?           → the project's own flake (templates/project/)
```

For `modules/`, choose the **most general** directory where it works
([ADR 0003](../adr/0003-platform-split.md)):

| Runs in | Works on | Directory |
|---------|----------|-----------|
| system | NixOS + darwin | `modules/common/` |
| system | NixOS | `modules/nixos/` |
| system | darwin | `modules/darwin/` |
| Home Manager | any OS | `modules/home/common/` |
| Home Manager | Linux | `modules/home/linux/` |
| Home Manager | macOS | `modules/home/darwin/` |

If a mostly portable module has one platform-specific piece, keep it in
`common` and guard that piece:

```nix
home.packages = [ pkgs.ouch ] ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.wl-clipboard-rs ];
```

When an interface is shared but its wiring differs by platform, put the interface in
`modules/common/` and the platform extras in `modules/{nixos,darwin}/`. See
`my.secrets`: the interface is in `modules/common/secrets.nix`, and
`modules/nixos/secrets.nix` adds the login password.

New files must be `git add`-ed before the flake can see them.

## Module shape

```nix
# One-line summary of what this does.
{ lib, config, pkgs, ... }:
let
  cfg = config.my.<name>;
in
{
  options.my.<name> = {
    enable = lib.mkEnableOption "<what it enables>";
    # further knobs, each with a type, default and description
  };

  config = lib.mkIf cfg.enable {
    # ...
  };
}
```

Rules ([ADR 0004](../adr/0004-module-contract.md)):

- **Namespace:** `my.*` only, nested by area: `my.ai.opencode`, `my.vcs.git`.
- **Inert by default:** emit nothing outside `mkIf cfg.enable`. The exceptions
  are data-only modules (`my.identity`, `my.theme`) and interfaces whose enable
  follows a fact (`my.secrets`).
- **No hidden enables:** a module never sets another module's `enable`.
  Profiles do that. A module *may* contribute to another module's lists, such as a
  Hyprland component appending to `my.hyprland.binds`.
- **No hard-coded user:** use `config.my.core.username` (system) or
  `config.home.username` / `config.my.identity` (Home Manager). This applies to
  hosts too.
- **No host names in modules:** if behaviour differs per host, add an option
  and set it in `hosts/<name>/`.
- **Option docs:** every option gets a description. `mkEnableOption ""` isn't allowed.
- **Platform guards:** modules under `linux/` or `darwin/` are only loaded on
  that platform. Don't assert the platform inside them.
- **Secrets:** never read a secret value at evaluation time. Take a *path*
  (`config.sops.secrets.<x>.path`) and pass it to the service
  ([ADR 0006](../adr/0006-secrets.md)).
- **Colours and fonts:** never hard-code them; read `config.my.theme`
  (see [Theme](#theme)).

### Layout

- `modules/<area>/<name>.nix` by default.
- `modules/<area>/<name>/default.nix` only when the module ships assets
  (configs, themes, scripts, data files) or groups sub-modules (`ai/`, `vcs/`,
  `hyprland/`). A directory with a `default.nix` owns its imports. `lib/`
  doesn't look inside it.
- Large modules split by concern inside their directory. For example,
  `modules/home/linux/hyprland/core/{options,look,binds,rules,render}.nix`.
- Large static data belongs in a data file next to the module, not in Nix
  (`modules/home/common/yazi/icons.toml`).
- Names starting with `_` are ignored by `importTree`.

## Profiles

([ADR 0005](../adr/0005-profiles.md))

- Plain modules with no `enable` option, **imported** by hosts.
- Every scalar uses `lib.mkDefault`. Lists and attrsets (such as `home.packages`)
  merge.
- A profile may import other profiles (`workstation` imports `base`; desktop
  Home Manager halves import `home/gui`).
- Desktop profiles come in pairs: `profiles/desktop/<de>/{nixos,home}.nix`.

## Hosts

- `hosts/<name>/default.nix` (system) and `hosts/<name>/home.nix` (Home Manager).
- Only explicit `imports`; no `readDir`.
- Split big hosts by concern: `hardware.nix`, `storage.nix`, `networking.nix`,
  `<service>.nix`.
- `lib.mkForce` in a host is a smell, so fix the profile instead. When it overrides
  an upstream NixOS module (not ours), keep it and add a comment saying why.
- Personal choices that aren't reusable, like app launch binds, belong in the
  host, not in a module option.

## Packages

- `pkgs/by-name/<name>/package.nix` is a normal `callPackage` function. It
  becomes `pkgs.<name>` everywhere and `.#<name>` as a flake package.
- To pin or patch a nixpkgs package, use the same name and take it as an
  argument: `{ foo, ... }: foo.overrideAttrs ...`. The overlay passes the
  nixpkgs version, so this doesn't recurse.
- Prefer the nixpkgs package. If a package must come from a flake input,
  re-export it in `overlays/default.nix`.

## Theme

([ADR 0011](../adr/0011-theme.md))

`config.my.theme` provides:

| Attribute | Value |
|-----------|-------|
| `hex.<role>` | `#rrggbb` |
| `colors.<role>` | bare hex, `rrggbb` |
| `name` | `rose-pine` / `rose-pine-moon`, for apps that ship the theme |
| `tmTheme` | the matching TextMate theme file |
| `fonts.{mono,sans}` | font names |
| `radius`, `gap`, `opacity` | shared shape values |

Roles are the Rosé Pine names: `base surface overlay muted subtle text love
gold rose pine foam iris highlightLow highlightMed highlightHigh`.

## Style

- `nix fmt` (nixfmt, deadnix, statix, shfmt, shellcheck) must be clean.
  `just check` and CI enforce it.
- Comment the *why*, not the *what*. Cite an ADR for non-obvious choices.
- Refactors are zero-diff (`just drvs` before and after). Behavioural changes say
  what changed in the commit message ([ADR 0009](../adr/0009-zero-diff-refactors.md)).
- If you generate a config for an app that has a validator, add a check
  ([ADR 0010](../adr/0010-validate-generated-config.md)).
