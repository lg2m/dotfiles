# Single source of truth for colours, fonts and shape (ADR 0011).
#
# Data-only like my.identity: it declares options and emits nothing on its
# own. Modules read `config.my.theme.*` instead of hard-coding hex values, so
# switching variant (main / moon) or font retints every consumer at once.
{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.my.theme;

  # Upstream TextMate themes (bat, yazi previews).
  tmThemes = pkgs.fetchFromGitHub {
    owner = "rose-pine";
    repo = "tm-theme";
    rev = "417d201beb5f0964faded5448147c252ff12c4ae";
    sha256 = "sha256-aNDOqY81FLFQ6bvsTiYgPyS5lJrqZnFMpvpTCSNyY0Y=";
  };

  # https://rosepinetheme.com/palette/ingredients
  variants = {
    main = {
      base = "191724";
      surface = "1f1d2e";
      overlay = "26233a";
      muted = "6e6a86";
      subtle = "908caa";
      text = "e0def4";
      love = "eb6f92";
      gold = "f6c177";
      rose = "ebbcba";
      pine = "31748f";
      foam = "9ccfd8";
      iris = "c4a7e7";
      highlightLow = "21202e";
      highlightMed = "403d52";
      highlightHigh = "524f67";
    };
    moon = {
      base = "232136";
      surface = "2a273f";
      overlay = "393552";
      muted = "6e6a86";
      subtle = "908caa";
      text = "e0def4";
      love = "eb6f92";
      gold = "f6c177";
      rose = "ea9a97";
      pine = "3e8fb0";
      foam = "9ccfd8";
      iris = "c4a7e7";
      highlightLow = "2a283e";
      highlightMed = "44415a";
      highlightHigh = "56526e";
    };
  };

  palette = variants.${cfg.variant};

  hexPair = s: i: lib.fromHexString (builtins.substring i 2 s);
  toRgb = hex: [
    (hexPair hex 0)
    (hexPair hex 2)
    (hexPair hex 4)
  ];

  fontType = lib.types.submodule {
    options = {
      name = lib.mkOption { type = lib.types.str; };
      size = lib.mkOption { type = lib.types.int; };
    };
  };
in
{
  options.my.theme = {
    variant = lib.mkOption {
      type = lib.types.enum (lib.attrNames variants);
      default = "main";
      description = "Rosé Pine variant used everywhere.";
    };

    name = lib.mkOption {
      type = lib.types.str;
      readOnly = true;
      default = if cfg.variant == "main" then "rose-pine" else "rose-pine-${cfg.variant}";
      description = "Upstream theme slug (`rose-pine`, `rose-pine-moon`), for apps that ship it.";
    };

    colors = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      readOnly = true;
      default = palette;
      description = "Palette as bare hex (`191724`).";
    };

    hex = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      readOnly = true;
      default = lib.mapAttrs (_: c: "#${c}") palette;
      description = "Palette as `#rrggbb`.";
    };

    rgb = lib.mkOption {
      type = lib.types.attrsOf (lib.types.listOf lib.types.int);
      readOnly = true;
      default = lib.mapAttrs (_: toRgb) palette;
      description = "Palette as `[ r g b ]` (zellij).";
    };

    tmTheme = lib.mkOption {
      type = lib.types.path;
      readOnly = true;
      default = "${tmThemes}/dist/${cfg.name}.tmTheme";
      defaultText = lib.literalExpression ''"''${rose-pine/tm-theme}/dist/''${config.my.theme.name}.tmTheme"'';
      description = "Matching TextMate theme (bat, yazi previews).";
    };

    fonts = {
      mono = lib.mkOption {
        type = fontType;
        default = {
          name = "Maple Mono NF";
          size = 13;
        };
        description = "Monospace font for terminals, bars and lock screen.";
      };
      sans = lib.mkOption {
        type = fontType;
        default = {
          name = "Atkinson Hyperlegible";
          size = 11;
        };
        description = "UI font for GTK/Qt apps.";
      };
    };

    radius = lib.mkOption {
      type = lib.types.int;
      default = 12;
      description = "Corner radius (px) shared by windows, bar popups, notifications and launcher.";
    };

    gap = lib.mkOption {
      type = lib.types.int;
      default = 8;
      description = "Base gap (px). Outer gaps are twice this.";
    };

    opacity = lib.mkOption {
      type = lib.types.float;
      default = 0.9;
      description = "Background opacity for terminals and translucent surfaces (blurred by the compositor).";
    };
  };
}
