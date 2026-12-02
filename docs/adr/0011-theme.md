---
title: "0011. One theme module, no theming framework"
description: my.theme holds the Rosé Pine palette, fonts and shape; every module reads it instead of hard-coding colours.
---

- Date: 2026-12-01

## Context

Rosé Pine hex values used to be copied by hand into about ten files, and they had
drifted: some used the main palette, some used Moon. Changing a colour meant
grepping.

## Decision

`modules/home/common/theme.nix` declares `my.theme`, a data-only module with
the variant (`main` / `moon`), the palette as `colors` (bare hex), `hex`
(`#rrggbb`) and `rgb` (`[ r g b ]`), fonts, corner radius, gap, opacity and
the matching upstream tmTheme.

Every module that needs a colour or font reads `config.my.theme`. Apps that
ship Rosé Pine themselves (ghostty, helix, bat, vicinae, Kvantum) are pointed at
the matching upstream name through `my.theme.name`. Everything else is rendered from
the palette.

## Consequences

- `my.theme.variant = "moon";` retints the desktop and shell.
- Radius, gap and opacity are shared, so the bar, notifications, launcher, lock
  screen and windows line up.
- No new flake input, and no surprise overrides of hand-tuned configs.
- Each new app needs its theme mapping written once, by hand.

## Alternatives considered

- **Stylix.** It themes many targets automatically, but its base16 mapping
  overrides hand-tuned configs unless each target is disabled, and it's a
  rolling-release input that has to track nixpkgs.
- **matugen / wallust (palette from wallpaper).** These conflict with a fixed Rosé Pine look.
