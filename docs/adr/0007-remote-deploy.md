---
title: "0007. Remote deploys use nixos-rebuild --target-host"
description: just deploy builds locally and activates over SSH; the target comes from inventory.nix.
---

- Date: 2026-09-30

## Context

mimir is an always-on box. Switching it used to mean SSHing in, pulling the
repo and rebuilding there.

## Decision

Deploy with the built-in `nixos-rebuild --target-host`, wrapped as
`just deploy <host>` and `just deploy-test <host>`. Build locally by default;
`--build-host` is available when the target is stronger. The target comes from
`inventory.nix` (`deploy.target`).

## Consequences

- No extra flake inputs or schemas.
- There's no automatic rollback if a deploy breaks networking. `just deploy-test`
  activates without a boot entry, so a reboot recovers.
- darwin and standalone Home Manager hosts switch locally.

## Alternatives considered

- **deploy-rs.** Magic rollback is nice, but it's another input and schema.
- **comin (pull-based GitOps).** Good for fleets; overkill for a few machines.
