# dotfiles

NixOS, nix-darwin and Home Manager configuration for all of my machines, in
one flake.

```sh
direnv allow     # or: nix develop
just             # list commands
just switch      # apply this machine's config
```

| Host | Kind | Role |
|------|------|------|
| thor | NixOS | workstation (Hyprland, NVIDIA, gaming) |
| mimir | NixOS | always-on box: CI runners, opencode server |
| syn0201 | Home Manager | corporate laptop |

## Layout

```text
inventory.nix     machines (facts)
hosts/<name>/     per-machine config (choices)
users/<name>/     identity and account
profiles/         bundles: nixos/, darwin/, home/, desktop/
modules/          building blocks under my.*: common/ nixos/ darwin/ home/{common,linux,darwin}/
pkgs/by-name/     our packages (exposed as pkgs.<name>)
secrets/          sops-encrypted, one file per host
templates/        skeletons for new hosts; project/ holds dev-environment templates
lib/ flake/       builders and flake outputs
docs/             design/ runbook/ adr/
```

Documentation starts at [docs/index.md](docs/index.md).
