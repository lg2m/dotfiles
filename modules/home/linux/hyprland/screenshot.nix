{
  lib,
  config,
  pkgs,
  ...
}:
let
  hyprCfg = config.my.hyprland;
  cfg = config.my.hyprland.screenshot;
  dir = "${config.home.homeDirectory}/Pictures/Screenshots";
in
{
  options.my.hyprland.screenshot = {
    enable = (lib.mkEnableOption "Enable screenshot tooling for Hyprland sessions.") // {
      default = true;
    };
  };

  config = lib.mkIf (hyprCfg.enable && cfg.enable) {
    home.sessionVariables.HYPRSHOT_DIR = dir;

    home.packages = [
      pkgs.hyprshot
      pkgs.grim
      pkgs.slurp
      pkgs.wl-clipboard-rs
      pkgs.libnotify
    ];

    # Annotate: arrows, blur, text, crop; Enter copies, Ctrl+S saves.
    programs.satty = {
      enable = true;
      settings = {
        general = {
          early-exit = true;
          copy-command = "wl-copy";
          initial-tool = "arrow";
          output-filename = "${dir}/satty-%Y-%m-%d_%H-%M-%S.png";
          actions-on-enter = [ "save-to-clipboard" ];
          actions-on-escape = [ "exit" ];
          corner-roundness = config.my.theme.radius;
        };
        font.family = config.my.theme.fonts.mono.name;
        color-palette.palette = map (c: config.my.theme.hex.${c}) [
          "love"
          "gold"
          "rose"
          "pine"
          "foam"
          "iris"
        ];
      };
    };

    my.hyprland = {
      binds = [
        {
          keys = "${hyprCfg.mod} + SHIFT + S";
          exec = "hyprshot -m region";
        }
        {
          keys = "${hyprCfg.mod} + CTRL + S";
          exec = "hyprshot -m window";
        }
        {
          keys = "${hyprCfg.mod} + ALT + S";
          exec = "hyprshot -m output";
        }
        {
          keys = "Print";
          exec = "hyprshot -m region --raw | satty --filename -";
        }
        {
          keys = "${hyprCfg.mod} + CTRL + SHIFT + S";
          exec = "hyprshot -m region --raw | satty --filename -";
        }
      ];

      windowRules = [
        {
          name = "satty-float";
          match.class = "^(com.gabm.satty)$";
          float = true;
          center = true;
        }
      ];
    };
  };
}
