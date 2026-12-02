---
title: "0005. Profiles are imported bundles that set mkDefault values; desktops are profile pairs"
description: Profiles bundle shared choices with lib.mkDefault so hosts override plainly; each desktop is a system half plus a Home Manager half.
---

- Date: 2026-09-30

## Context

Profiles bundle common choices ("every workstation has Bluetooth and
PipeWire"). Hosts must be able to override any of them without `mkForce`.
Desktop setup used to be split between a system module, a home module and
host-specific overrides.

## Decision

- Profiles are plain modules **imported** by hosts. They have no `enable` option, and
  they may import other profiles (`workstation` imports `base`).
- Every scalar a profile sets is wrapped in `lib.mkDefault`. Lists and
  attrsets (`home.packages`) merge.
- Hosts set values plainly. `lib.mkForce` in a host is a smell, except when it
  overrides an upstream NixOS module; then a comment says why.
- Each desktop is a pair of profiles used together:
  `profiles/desktop/<de>/{nixos,home}.nix`. A host picks zero or one.
  The Home Manager half imports `profiles/home/gui.nix`.

## Consequences

- Host files read as "profiles plus deltas".
- Removing a package a profile adds means not using that profile, or
  splitting it. Lists can't be overridden with `mkDefault`.
- Switching a host's desktop changes two imports.
