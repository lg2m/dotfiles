---
title: Desktop
description: Desktop profiles, the Hyprland module structure, keybinds, theme and bar.
---

Desktops are profile pairs ([ADR 0005](../adr/0005-profiles.md)). A host
imports zero or one pair.

| Desktop | System half | Home Manager half | Used by |
|---------|-------------|-------------------|---------|
| Hyprland | `profiles/desktop/hyprland/nixos.nix` | `profiles/desktop/hyprland/home.nix` | thor |
| Plasma 6 | `profiles/desktop/plasma/nixos.nix` | `profiles/desktop/plasma/home.nix` | mimir |
| none | – | – | headless machines |

To switch a host's desktop, change both imports:

```nix
# hosts/<name>/default.nix
../../profiles/desktop/hyprland/nixos.nix

# hosts/<name>/home.nix
../../profiles/desktop/hyprland/home.nix
```

Each desktop's Home Manager half imports `profiles/home/gui.nix` (fonts, terminal,
rice, desktop apps) and links `wallpapers/` to `~/Pictures/wallpapers`.
Hosts whose desktop isn't managed here, such as the corporate laptop or a Mac, import
`gui.nix` directly.

## Hyprland

### Module boundaries

| What | Where |
|------|-------|
| Reusable system foundations (portal, xwayland, gpu-screen-recorder caps) | `modules/nixos/hyprland.nix` (`my.hyprland.enable`) |
| The `my.hyprland.*` interface | `modules/home/linux/hyprland/core/options.nix` |
| Look and feel (`hl.config` defaults, curves, animations) | `modules/home/linux/hyprland/core/look.nix` |
| Shared binds / window rules | `modules/home/linux/hyprland/core/{binds,rules}.nix` |
| Lua rendering, bind assertions, Wayland env | `modules/home/linux/hyprland/core/render.nix` |
| Session components (eww, mako, hypridle, hyprlock, vicinae, awww, screenshot, screencast, clipboard, thunar) | `modules/home/linux/hyprland/<component>.nix`, or `<component>/` with assets (eww) (`my.hyprland.<component>.enable`, off unless the profile enables it) |
| Session daemons (polkit agent, OSD, night light, colour picker, wiremix/bluetui TUIs) | `modules/home/linux/hyprland/services.nix` (`my.hyprland.services.<x>.enable`) |
| Compositor plugins (Hyprspace overview) | `modules/home/linux/hyprland/plugins.nix` (`my.hyprland.plugins.<x>.enable`) |
| GTK / Qt / icons / cursor | `modules/home/linux/appearance.nix` (`my.appearance.enable`) |
| Colours, fonts, radius, gaps | `modules/home/common/theme.nix` (`my.theme`, [ADR 0011](../adr/0011-theme.md)) |
| "A Hyprland desktop" (SDDM, default session, which components) | `profiles/desktop/hyprland/` |
| Monitor layout, tiling layout, startup apps, app launch binds, autologin | `hosts/<name>/` |

If a setting would make sense on another Hyprland machine, it belongs in the
module or profile, not the host.

### Theme

Everything visual reads `config.my.theme` ([ADR 0011](../adr/0011-theme.md)): window borders,
shadows, the eww bar (`_theme.scss` is generated), mako, hyprlock, vicinae,
swayosd, satty, GTK/Kvantum, and the terminal apps (ghostty on syn0201, helix, bat,
yazi, fzf, starship, btop, wiremix, opencode). To retint everything:

```nix
my.theme.variant = "moon";   # Rosé Pine Moon instead of main
my.theme.radius = 8;         # windows, bar, popups, notifications, launcher
my.theme.gap = 6;            # inner gap; outer gaps and bar inset are 2x
```

### Config format (Lua)

Hyprland 0.57 removed hyprlang (`hyprland.conf`); it only reads
`~/.config/hypr/hyprland.lua`. Home Manager generates that file
(`configType = "lua"`). Modules never write raw Hyprland syntax; they append
structured data to `my.hyprland.*`, and `core/render.nix` renders it:

| Option | Renders to |
|--------|-----------|
| `binds` (`{ keys; exec \| dispatcher; execRules; flags; }`) | `hl.bind(keys, hl.dsp.exec_cmd(...) \| <dispatcher \| function>, flags)` |
| `startup` | `hl.exec_cmd` inside `hl.on("hyprland.start", ...)` |
| `monitors` / `windowRules` / `workspaceRules` / `layerRules` | `hl.monitor` / `hl.window_rule` / `hl.workspace_rule` / `hl.layer_rule` |
| `layout` | `general.layout` (`dwindle`, `scrolling`, `master`, `monocle`) |
| `settings` | `hl.config(...)`; `core/look.nix` fills it at `mkDefault`, so set a leaf plainly to override it |
| `pluginPackages` | `hl.plugin.load(...)` |

`dispatcher` may be a `function() ... end` body for binds that need logic
(game mode, plugin calls).

`hyprctl dispatch` now takes a Lua dispatcher, e.g.
`hyprctl dispatch 'hl.dsp.focus({ workspace = 3 })'`. The legacy
`hyprctl dispatch workspace 3` form errors.

The `hyprland-<host>-<user>` flake check runs `Hyprland --verify-config` on
the generated file, so `just check` and CI fail if the compositor would reject
it, including unknown option names ([Checks and CI](checks.md)).

Shared binds only cover the session itself. App launchers that are a personal
choice (chat, music) are host binds; see `hosts/thor/home.nix`.

### Keybinds

| Keys | Action |
|------|--------|
| `Super+Space` | Vicinae launcher |
| `Super+Return` / `Super+B` / `Super+E` | Terminal / browser / file manager (Thunar) |
| `Super+Shift+Q` / `Super+F` / `Super+Shift+Space` | Close / fullscreen / float window |
| `Super+1…0` (+`Shift`) | Go to (move window to) workspace |
| `Super+[` / `Super+]` | Previous / next occupied workspace |
| `Super+V` / `Super+;` / `Super+Tab` | Clipboard history / emoji / window switcher |
| `Super+O` | Workspace overview (Hyprspace) |
| `Super+H/J/K/L` (+`Shift`) | Focus (move) window |
| `Super+Ctrl+H/J/K/L` | Resize |
| `Super+R` | Scrolling: cycle column width (dwindle: toggle split) |
| `Super+C`, `Super+,` / `Super+.`, `Super+M` | Scrolling: center column, swap columns, consume/expel |
| `` Super+` `` / `` Super+Shift+` `` | Scratchpad toggle / send window to it |
| `Super+P` | Pin floating window |
| `Super+F1` | Game mode (no gaps/blur/animations); again to restore |
| `Super+W` | Next wallpaper (also rotates every 15 min via `wallpaper.timer`) |
| `Super+Ctrl+R` | Reload config |
| `Super+Shift+C` | Colour picker (copies hex) |
| `Super+A` | Audio mixer (wiremix in a Rex Rune window) |
| `Super+Shift+S` / `Super+Ctrl+S` / `Super+Alt+S` | Screenshot region / window / output |
| `Print`, `Super+Ctrl+Shift+S` | Screenshot region → annotate in satty |
| `Super+Shift+R` / `Super+Alt+R` | Record region / output (again to stop) |
| `Super+Shift+X` | Lock |
| `Super+N` | Do-not-disturb |
| `Super+Shift+B` | Restart the bar |
| `Super+Shift+E` | Exit Hyprland |

thor adds `Super+T` / `Super+S` / `Super+D` for Teams, Spotify and Discord.

With `my.hyprland.services.tui` on (the profile default), Bluetooth and audio
are terminal apps: `bluetui` and `wiremix`. The workstation profile then
leaves out blueman and pavucontrol.

### Per-host settings

```nix
# hosts/thor/home.nix
my.hyprland = {
  layout = "scrolling";   # 32:9 ultrawide
  monitors = [ { output = ""; mode = "5120x1440@239.76"; position = "auto"; scale = 1; } ];
  startup = [ "goxlr-daemon" ];
  # binds (app launchers), windowRules, workspaceRules, settings, apps.{terminal,browser}
};
```

### Bar (eww)

`modules/home/linux/hyprland/eww/`. A floating, blurred pill inset by the
outer window gap. It runs as the `eww` systemd user service, starts with
`graphical-session.target` and restarts on crash. `home-manager switch`
restarts it automatically when `eww.yuck`/`eww.scss`/`_theme.scss` change.

| Action | How |
|--------|-----|
| Restart the bar | `Super+Shift+B` or `systemctl --user restart eww` |
| Reload config in place | `eww reload` |
| Debug | `eww logs`, `eww state`, `journalctl --user -u eww` |
| Toggle do-not-disturb | `Super+N` or the bell icon (mako `do-not-disturb` mode) |

Layout: workspaces (only occupied plus the active one; scroll to cycle) · git
`repo:branch` of the focused window | window title | media · CPU/mem/net ·
tray · rec/DND · volume (scroll / click to mute / right-click for wiremix) · clock
(click for the calendar) · power menu.

Data comes from event-driven listeners in `eww/scripts/`: the Hyprland socket2,
`pactl subscribe`, `playerctl --follow`, and a 2s stats sampler. There's no
per-second `hyprctl` polling. Each script is a `writeShellApplication` with
its own runtime deps; Nix substitutes their paths into `eww.yuck` (`@hypr@` etc.).
To iterate without switching, run a second instance:
`eww -c /tmp/ewwt daemon && eww -c /tmp/ewwt open bar-main` with a copy of the
built yuck, `eww.scss` and `_theme.scss` (`nix build .#nixosConfigurations.thor.config.home-manager.users.zmeyer.home-files` → `.config/eww/`).

### Validation

```sh
nix eval .#nixosConfigurations.thor.config.programs.hyprland.enable
nix eval .#nixosConfigurations.thor.config.home-manager.users.zmeyer.wayland.windowManager.hyprland.enable
nix build .#checks.x86_64-linux.hyprland-thor-zmeyer   # Hyprland parses the generated lua
just test          # activate without a boot entry
just switch
```

### Smoke test checklist

- Plymouth splash (`rings`) at boot, then SDDM straight into Hyprland (autologin on thor).
- Monitor layout and workspaces are correct.
- Launcher + clipboard history (vicinae), notifications (mako), idle/lock
  (hypridle/hyprlock), wallpaper transitions (awww), screenshots + satty,
  recording (gpu-screen-recorder), OSD on media keys (swayosd), overview
  (`Super+O`), polkit prompts (hyprpolkitagent), mixer (`Super+A` and
  right-clicking the volume icon open wiremix).
- Clipboard, browser/Electron apps under Wayland, 1Password prompts, Steam.

## Plasma

Plasma manages its own session config, so the Home Manager half only imports
`gui.nix` and links the wallpapers. Printing (CUPS) comes with the Plasma
system profile.
