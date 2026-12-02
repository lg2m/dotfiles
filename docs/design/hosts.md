---
title: Hosts
description: The machines, their roles and per-host notes.
---

The authoritative facts are in `inventory.nix`. This page adds the human context.

| Host | Kind | Platform | Role | Desktop | Profiles | Deploy | sops |
|------|------|----------|------|---------|----------|--------|------|
| **thor** | nixos | x86_64-linux | Primary workstation: NVIDIA GPU, development, gaming | Hyprland (SDDM autologin) | `nixos/workstation`, `nixos/docker`, `nixos/gaming`, `desktop/hyprland`; Home Manager: `home/dev`, `home/docker` | local `just switch` | recipient in `.sops.yaml`; no secrets file yet |
| **mimir** | nixos | x86_64-linux | Always-on AMD box: GitHub Actions runners (Waypoint, lg2m), opencode server on the tailnet | Plasma 6 | `nixos/workstation`, `nixos/docker`, `nixos/always-on`, `desktop/plasma`; Home Manager: `home/dev`, `home/docker` | `just deploy mimir` | recipient in `.sops.yaml`; no secrets file yet |
| **syn0201** | home | x86_64-linux | Corporate laptop; only `~` is managed | (corporate) | `home/dev`, `home/gui` | local `just switch` | not enrolled (user age key needed) |

## thor

- `/data` is LUKS2 on the 2 TB Crucial NVMe, unlocked at boot from
  `/root/.keys/data.key` (`hosts/thor/storage.nix`). Set it up with
  `scripts/setup-thor-storage`.
- The 500 GB Samsung NVMe is a Windows disk with its own EFI partition. NixOS
  doesn't mount it; boot it from the firmware boot menu.
- Mesh broker ports are open only on `docker0`, and loose reverse-path filtering
  applies only on `mesh*` bridges (`hosts/thor/networking.nix`).
- Meraki L2TP VPN through NetworkManager (`my.networkmanager.merakiVpn`). The env
  file is `/etc/nm-secrets/meraki-vpn.env` until thor is enrolled in sops.
- Hyprland on a 32:9 monitor with the scrolling layout. App launch binds
  (Teams, Spotify, Discord) are set in `hosts/thor/home.nix`.

## mimir

- **GitHub runners:** two Waypoint-Interactive organization runners
  (`hosts/mimir/waypoint-runner.nix`, token in `hosts/mimir/waypoint-token.nix`)
  and per-repository lg2m runners from `lg2mRepos` (`hosts/mimir/github-runners.nix`,
  none yet). All share the CPU- and memory-limited `github-runners` slice. See
  [ADR 0013](../adr/0013-ci-runners.md) and the [runbook](../runbook/ci-runners.md).
- `opencode serve` listens on `127.0.0.1:4096` and is exposed as
  `https://mimir.<tailnet>.ts.net` through `tailscale serve`.
- SSH and mosh are tailnet-only (`openFirewall = false`), key-only, with `AllowUsers zmeyer`.
- It never sleeps (`profiles/nixos/always-on.nix`).

## syn0201

- Standalone Home Manager. Ghostty is installed by IT, so Home Manager only writes its
  config (`my.ghostty.installPackage = false`).
- It uses `~/.ssh/syn0201_ed25519` to reach thor and mimir.

## SSH mesh

Derived from `sshFrom` in the inventory:

```text
syn0201 ──▶ thor
syn0201 ──▶ mimir
thor    ──▶ mimir
```

## Adding a machine

Follow the runbook for [NixOS](../runbook/add-host-nixos.md),
[macOS](../runbook/add-host-darwin.md) or
[standalone Home Manager](../runbook/add-host-home.md), then add a row here.
