---
title: "0002. Four layers: inventory, hosts, profiles, modules"
description: Machine facts live in inventory.nix, per-machine choices in hosts/, opinions in profiles/ and reusable building blocks in modules/.
---

- Date: 2026-09-30

## Context

Each host used to be hand-assembled in `flake.nix`, and one host's
configuration was spread across four directories. Cross-host data was copied
by hand: SSH public keys were pasted into `authorizedKeys`, and SSH client
blocks were hard-coded on each machine. More machines, including a Mac, are
planned.

## Decision

Four layers, each with one job:

| Layer | Path | Holds |
|-------|------|-------|
| Inventory | `inventory.nix` | **Facts** other machines need: `kind`, `system`, `user`, SSH host key, user key, `sshFrom`, deploy target. Pure data. |
| Hosts | `hosts/<name>/` | **Choices** for one machine: which profiles, toggles, hardware, machine-only services |
| Profiles | `profiles/**` | **Opinions** shared by a class of machines ([0005](0005-profiles.md)) |
| Modules | `modules/**` | **Capabilities**: option-gated building blocks under `my.*` ([0004](0004-module-contract.md)) |

`lib/` turns each inventory entry into a `nixosConfiguration`,
`darwinConfiguration` or `homeConfiguration`, and passes `inventory`, `host`
and `hostName` to every module. `flake.nix` stays thin; flake-parts modules in
`flake/` wire up outputs, and no host is named there.

Cross-host wiring is derived from the inventory: `authorized_keys`, `~/.ssh/config`
host blocks, `just deploy` targets.

`lib/` validates the inventory before it builds anything. An unknown `kind`,
or an `sshFrom` entry that names a missing host or a host without a `userKey`,
stops evaluation with the host and the reason. Without the check, such a typo
removes the host from every output, or authorises nobody, with no error.

## Consequences

- Adding a host means one inventory entry plus one `hosts/<name>/` directory.
- A host's full configuration is readable in one place.
- Adding a machine or rotating a key updates every other machine's SSH config on its next switch.
- Public keys are committed, which is fine because they're public.
- `lib/` is a small amount of custom code to maintain.

## Alternatives considered

- **Dendritic pattern (every file a flake-parts module).** Very DRY, but less
  conventional and harder to debug. Not worth it at this scale.
- **Hand-written `nixosSystem` calls.** Fine for two hosts, but repetitive at five.
