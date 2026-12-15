---
title: Hosts
description: The machines, their roles and per-host notes.
---

The authoritative facts are in `inventory.nix`. This page adds the human context.

| Host | Kind | Platform | Role | Desktop | Profiles | Deploy | sops |
|------|------|----------|------|---------|----------|--------|------|
| **thor** | nixos | x86_64-linux | Primary workstation: NVIDIA GPU, development, gaming | Hyprland (SDDM autologin) | `nixos/workstation`, `nixos/docker`, `nixos/gaming`, `desktop/hyprland`; Home Manager: `home/dev`, `home/docker` | local `just switch` | enrolled (`secrets/hosts/thor.yaml`) |
| **mimir** | nixos | x86_64-linux | Always-on AMD box: GitHub Actions runners (small and large, per organization or lg2m repository), opencode server on the tailnet | Plasma 6 | `nixos/workstation`, `nixos/docker`, `nixos/always-on`, `desktop/plasma`; Home Manager: `home/dev`, `home/docker` | `just deploy mimir` | enrolled (`secrets/hosts/mimir.yaml`) |
| **ymir** | nixos | x86_64-linux | System76 Pangolin 14 development laptop | Hyprland (SDDM) | `nixos/workstation`, `nixos/docker`, `desktop/hyprland`; Home Manager: `home/dev`, `home/docker` | `just deploy ymir` | enrolled (`secrets/hosts/ymir.yaml`) |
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

## ymir

- Helium opens HTTP and HTTPS links and HTML files by default. Firefox and Ladybird are also installed. Home Manager writes these associations to `~/.config/mimeapps.list`.
- Ryzen 7 7840U with Radeon 780M graphics, LUKS-encrypted ext4 root and systemd-boot.
- The boot menu stays open for five seconds. Text mode keeps the disk unlock prompt and early boot errors visible.
- Press `Super+Shift+N` to manage Wi-Fi locally with NetworkManager (`nmtui`), even when Rex Rune is attached to another machine.
- Open Mullvad VPN to sign in and connect on demand. Use `mullvad status` to check the tunnel and `mullvad disconnect` to return to normal routing.
- `ymir-tailnet.service` routes Tailscale's IPv4 and IPv6 ranges (including MagicDNS) through `tailscale0`. The [Mullvad split-tunnel mark](https://mullvad.net/en/help/split-tunneling-with-linux-advanced) applies only on that interface. Tailscale ACLs still govern access. Other services using shared `100.64.0.0/10` addresses can conflict.
- With Mullvad connected, check `resolvectl query thor` (Tailscale), `ssh thor hostname` and `ip route get 1.1.1.1` (Mullvad). Test again after reconnecting. The workaround depends on Mullvad's Linux firewall and route priorities.
- SSH uses `~/.ssh/ymir_ed25519` for outbound connections. Incoming SSH is key-only over Tailscale.
- GitHub uses a separate `github_ed25519` key from sops. Keep game engines and toolchains in project flakes.
- Three-finger horizontal swipes switch workspaces. Tap-to-click and natural scrolling are enabled.
- The laptop uses balanced power on AC and power saver on battery. Closing the lid suspends unless docked or using an external display.

## syn0201

- Standalone Home Manager on Ubuntu. Rex Rune uses Nix-provided Mesa Vulkan drivers.
  IT installs Ghostty; Home Manager still configures it as a fallback.
- It uses `~/.ssh/syn0201_ed25519` to reach thor, mimir and ymir.

## Rex

Every host runs a personal Rex server as the `rex` systemd user service
(`my.rex.server`, from `profiles/home/dev`). On thor, mimir and ymir, lingering keeps
it running across logouts. The Rex Rune desktop client runs on thor, ymir and syn0201.
mimir runs the server and CLI. syn0201 runs without managed lingering,
so its sessions end at logout. Attach from Rex Rune with
`ssh://zmeyer@<host>`. For example, run `rex-rune --endpoint ssh://zmeyer@mimir`
from thor or ymir. Each machine uses its own SSH key. See [ADR 0015](../adr/0015-rex.md).

## SSH mesh

Derived from `sshFrom` in the inventory:

```text
syn0201 ──▶ thor
syn0201 ──▶ mimir
syn0201 ──▶ ymir
thor    ◀─▶ mimir
thor    ◀─▶ ymir
ymir    ◀─▶ mimir
```

## Adding a machine

Follow the runbook for [NixOS](../runbook/add-host-nixos.md),
[macOS](../runbook/add-host-darwin.md) or
[standalone Home Manager](../runbook/add-host-home.md), then add a row here.
