---
title: Hosts
description: The machines, their roles and per-host notes.
---

The authoritative facts are in `inventory.nix`. This page adds the human context.

| Host | Kind | Platform | Role | Desktop | Profiles | Deploy | sops |
|------|------|----------|------|---------|----------|--------|------|
| **thor** | nixos | x86_64-linux | Primary workstation: NVIDIA GPU, development, gaming | Hyprland (SDDM autologin) | `nixos/workstation`, `nixos/docker`, `nixos/gaming`, `desktop/hyprland`; Home Manager: `home/dev`, `home/docker` | local `just switch` | enrolled (`secrets/hosts/thor.yaml`) |
| **mimir** | nixos | x86_64-linux | Always-on AMD box: GitHub Actions runners (small and large, per organization or lg2m repository), opencode server on the tailnet | Plasma 6 | `nixos/workstation`, `nixos/docker`, `nixos/always-on`, `desktop/plasma`; Home Manager: `home/dev`, `home/docker` | `just deploy mimir` | enrolled (`secrets/hosts/mimir.yaml`) |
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
  file comes from sops (`meraki-vpn.env`).
- Hyprland on a 32:9 monitor with the scrolling layout. App launch binds
  (Teams, Spotify, Discord) are set in `hosts/thor/home.nix`.
- Browsers: Helium (default), Firefox and Ladybird
  (`my.browsers`, `modules/home/linux/browsers/`).
- Every agent CLI gets a global rule to keep its worktrees and scratch under
  the project's `.lane/trees/` (never `/tmp`) and to clean up after itself
  (`modules/home/common/ai/agent-context.md`). `.lane/` is ignored globally by
  git. As a backstop, systemd-tmpfiles ages `/tmp` out after 3 days instead
  of 10.

## mimir

- **GitHub runners:** one small (`mimir-small`) and one large (`mimir-large`)
  runner for each scope in `hosts/mimir/github-runners.nix`: every organization
  (Waypoint-Interactive and major-engineering) and each lg2m repository in `lg2mRepos` (none yet).
  All share the CPU- and memory-limited `github-runners` slice. See
  [ADR 0013](../adr/0013-ci-runners.md) and the [runbook](../runbook/ci-runners.md).
- `opencode serve` listens on `127.0.0.1:4096` and is exposed as
  `https://mimir.<tailnet>.ts.net` through `tailscale serve`.
- SSH and mosh are tailnet-only (`openFirewall = false`), key-only, with `AllowUsers zmeyer`.
- It never sleeps (`profiles/nixos/always-on.nix`).
- Helium is the only browser (`my.browsers`).

## syn0201

- Standalone Home Manager. IT installs Ghostty, so Home Manager only writes its
  config (`my.ghostty.installPackage = false`) and sets `TERMINAL=ghostty`.
  The Rex server and CLI run here, but not the Rex Rune client (it needs nixGL
  on a non-NixOS host).
- It uses `~/.ssh/syn0201_ed25519` to reach thor and mimir.

## Rex

Every host runs a personal Rex server as the `rex` systemd user service
(`my.rex.server`, from `profiles/home/dev`). On thor and mimir, lingering keeps
it running across logouts, and the Rex Rune client is installed
(`profiles/home/gui`). syn0201 has the server and CLI only, without lingering,
so its sessions end at logout. Attach from Rex Rune with
`ssh://zmeyer@<host>`. See [ADR 0015](../adr/0015-rex.md).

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
