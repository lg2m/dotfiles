---
title: "0010. Generated app configs are validated in flake checks"
description: Configs that apps would silently ignore or reject at runtime are checked by the app itself or its published schema during nix flake check.
---

- Date: 2026-12-02

## Context

Nix type-checks *our* options, but not the files we generate for apps.
Hyprland 0.57 dropped its old config format without warning, and a rejected
`hyprland.lua` only shows up at the next login. Yazi ignores unknown keys, so a
misspelt option does nothing at all. There's no Mac yet, so a package that's
broken on darwin goes unnoticed until one arrives.

## Decision

`flake/checks.nix` adds a check per Home Manager user for each generated config
that has a validator:

| Check | Validates with |
|-------|----------------|
| `hyprland-<host>-<user>` | `Hyprland --verify-config` from the package that will run it |
| `yazi-<host>-<user>` | `check-jsonschema` against the upstream schemas (`yazi-schemas` input, pinned to the packaged yazi) |
| `eval-darwin-template` | evaluates `templates/darwin` as a stand-in aarch64-darwin host, on Linux, for both Nix installers |
| `eval-nixos-template` | evaluates `templates/nixos` as a stand-in x86_64-linux host |

New apps with a `--verify`/`--check` mode or a published schema get a check of the
same shape. The checks are cheap, so CI builds them ([0008](0008-tooling-and-ci.md)).

## Consequences

- A config the app would reject or ignore fails `just check` and CI.
- The `yazi-schemas` pin has to move with yazi. A schema newer than the binary
  rejects valid config.
- Templates must stay buildable, because they're tested like hosts.
