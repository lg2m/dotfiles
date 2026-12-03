---
title: Start a project
description: Create a per-project dev environment from a flake template and load it with direnv.
---

Language toolchains live in each project's flake, not in this one
([ADR 0014](../adr/0014-project-toolchains.md)). This flake ships the templates
(`flake/templates.nix`, `templates/project/`).

```sh
mk ~/Development/repos/github.com/lg2m/thing
git init
nix flake init -t dotfiles#rust     # or: #zig  #node  (no name: the minimal shell)
git add -A                          # a flake only sees files that git tracks
direnv allow
```

`dotfiles` is a registry entry that points at `github:lg2m/dotfiles`, so a
template is available once it's pushed. To use
a template from the working tree, pass the path: `nix flake init -t ~/Development/repos/github.com/lg2m/dotfiles#rust`.

| Template | Shell contains | Change the version in |
|----------|----------------|-----------------------|
| `default` | `just` | – |
| `rust` | the toolchain from `rust-toolchain.toml` (rustc, cargo, clippy, rustfmt, rust-analyzer), `just` | `rust-toolchain.toml` |
| `zig` | `zig`, the matching `zls`, `just` | `flake.nix` (`zig_0_16` and `zls_0_16`, for example) |
| `node` | `nodejs`, `pnpm`, `just` | `flake.nix` (`nodejs_22`, for example) |

Each template has an `.envrc` (`use flake`) and a `.gitignore` for `.direnv/`
and `result`. `nix flake init` stops if the directory already has one of
these files, so run it before you add your own `.gitignore`.

## Work in the shell

`cd` into the project and direnv loads the shell. The first load builds it.
Later loads read the nix-direnv cache.

To enter the shell without direnv, run `nix develop`. It stays in zsh
(`nix-your-shell`).

`nh clean` keeps the newest shell of every project (`--keep-one`), so a project
that was idle for weeks doesn't rebuild on the next `cd`.

## Add a tool to one project

Add the package to `packages` in the project's `flake.nix`. Find the attribute
name with `tv nix-search-tv` or `nh search <name>`. direnv reloads the shell
when `flake.nix` changes.

## Add a template

1. Create `templates/project/<name>/` with a `flake.nix`, an `.envrc` and a
   `.gitignore`.
2. Add it to `flake.templates` in `flake/templates.nix`.
3. `git add` the new files, then check it: `nix flake init -t .#<name>` in an
   empty directory, followed by `nix develop`.
