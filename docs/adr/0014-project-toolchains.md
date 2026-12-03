---
title: "0014. Language toolchains live in project flakes"
description: Hosts install tools, not toolchains; each project gets its dev environment from a flake template and direnv.
---

- Date: 2026-12-03

## Context

A toolchain installed on a host has one version for every project and leaks
into builds that should declare what they need. Projects still need a fast way
to start: `nix flake init` was run bare 25 times, each followed by writing the
same `devShells` boilerplate by hand.

## Decision

Hosts install tools that work on any project (editor, shell, search, VCS,
language servers for config formats). Compilers, runtimes and their language
servers (`rustc`, `zig`, `node`, `rust-analyzer`, `zls`) come from the
project's own flake.

One exception: the opencode module (`modules/home/common/ai/opencode/`) has
installed `bun` since the first commit. opencode keeps a `bun.lock` for its
plugins in `~/.config/opencode`.

This flake exports `templates` (`flake/templates.nix`, `templates/project/`):
`default`, `rust`, `zig` and `node`. Each is a plain `devShells.default` with
an `.envrc` (`use flake`). Every host pins the registry entry `dotfiles` to
`github:lg2m/dotfiles` (`modules/common/nix.nix` for system hosts,
`modules/home/common/registry.nix` for standalone Home Manager), so
`nix flake init -t dotfiles#rust` works from any directory.

The shell is loaded by direnv with nix-direnv. `nh clean` runs with
`--keep-one`, so the newest shell of every project survives garbage collection.

## Consequences

- A project's toolchain version is in its repo and its lock file.
- A new project is three commands ([Start a project](../runbook/new-project.md)).
- A template is only available from the registry after it's pushed.
- The registry entry is a reference to the remote, not `inputs.self`. Pinning
  `self` would put this repo's source in every host's closure, so any edit,
  docs included, would change every derivation and break zero-diff checks
  ([0009](0009-zero-diff-refactors.md)).
- Unpackaged binaries that a project downloads run through nix-ld on
  workstations.

## Alternatives considered

- **devenv.** It adds services, a process manager and its own eval cache, but
  it needs its own CLI and a `devenv.nix` beside the flake. Worth it for one
  service-heavy project, not as the default.
- **flox, devbox.** They generate Nix from a manifest. That hides the layer
  this repo is built on.
- **mise, proto.** They download prebuilt toolchains, which need nix-ld on
  NixOS and aren't pinned by the flake lock.
- **`github:NixOS/templates` or the-nix-way/dev-templates.** They work, but
  they don't match the conventions here (`just`, `nixfmt-tree`, the same three
  systems).
