---
title: "0003. Modules are split by the platform they run on"
description: modules/{common,nixos,darwin} for system config and modules/home/{common,linux,darwin} for Home Manager, loaded per platform.
---

- Date: 2026-09-30

## Context

All Home Manager modules used to live in one `shared` directory, including Linux-only
ones (Hyprland, `wl-copy` aliases). With a Mac planned, "shared" would stop
meaning anything.

## Decision

```text
modules/
  common/        system-level, NixOS and nix-darwin
  nixos/         system-level, NixOS only
  darwin/        system-level, nix-darwin only
  home/
    common/      Home Manager, any OS
    linux/       Home Manager, Linux only
    darwin/      Home Manager, macOS only
```

`lib/` loads only the directories that apply to a host's platform, so
Linux-only options don't exist on a Mac, and setting one there is an error.
Profiles follow the same split (`profiles/{nixos,darwin,home}`).

Put a module in the *most general* directory where it works. If a small part
of it is platform-specific, guard that part with
`pkgs.stdenv.hostPlatform.is{Linux,Darwin}` instead of splitting the module.
Modules under `linux/` or `darwin/` don't assert their platform, because loading already guarantees it.

## Consequences

- There's a clear answer to "where does this go?"
- A host can't accidentally use another platform's options.
- Common modules must keep their platform guards honest. The darwin template
  is evaluated in CI so a Linux-only package in a common module fails early
  ([0010](0010-validate-generated-config.md)).
