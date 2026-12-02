# 0014. One theme module, no theming framework

- Status: accepted
- Date: 2026-12-01

## Context

Rosé Pine hex values were copied by hand into ~10 files (eww, mako, the old yofi launcher,
hyprlock, starship, fzf, zellij RGB arrays, yazi, opencode). They had
drifted: some used the main palette, some Moon, and ghostty overrode its
theme with a black background. Changing a colour meant grepping.

## Decision

`modules/home/common/theme.nix` declares `my.theme`: a data-only module (like
`my.identity`) with the variant (`main` / `moon`), the palette as `colors`
(bare hex), `hex` (`#rrggbb`) and `rgb` (`[ r g b ]`), fonts, corner radius,
gap and opacity, plus the matching upstream tmTheme.

Every module that needs a colour reads `config.my.theme.*`. Apps that ship
Rosé Pine themselves (ghostty, helix, bat, vicinae, kvantum, btop via a
generated file) are pointed at the matching upstream name via
`my.theme.name`; the rest are rendered from the palette.

## Consequences

- `my.theme.variant = "moon";` retints the whole desktop and shell.
- Radius/gap/opacity are shared, so the bar, notifications, launcher, lock
  screen and windows line up.
- No new flake input, no surprise overrides of hand-tuned configs.
- Adding an app means writing its theme mapping once, by hand.

## Alternatives considered

- Stylix — themes many targets automatically, but its base16 mapping
  overrides hand-tuned configs unless each target is disabled, and it adds a
  rolling-release input that must be updated in lockstep with nixpkgs.
- matugen / wallust (palette from wallpaper) — conflicts with a fixed
  Rosé Pine identity.
