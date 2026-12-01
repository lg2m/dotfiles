{
  lib,
  config,
  ...
}:
let
  hyprCfg = config.my.hyprland;
  cfg = config.my.hyprland.mako;
  theme = config.my.theme;
  inherit (theme) hex;
in
{
  options.my.hyprland.mako = {
    enable = (lib.mkEnableOption "Enable Mako notifications for Hyprland sessions.") // {
      default = true;
    };
  };

  config = lib.mkIf (hyprCfg.enable && cfg.enable) {
    services.mako = {
      enable = true;
      settings = {
        sort = "-time";
        layer = "overlay";
        anchor = "top-right";
        # Below the bar (32px) plus the outer window gap.
        margin = "${toString (32 + theme.gap * 2)},${toString (theme.gap * 2)},0,${toString (theme.gap * 2)}";
        width = 380;
        height = 160;
        max-visible = 6;

        font = "${theme.fonts.mono.name} 11";
        icons = true;
        max-icon-size = 40;
        markup = true;
        format = ''<span weight="bold">%s</span>\n%b'';

        background-color = "${hex.surface}e6";
        text-color = hex.text;
        border-color = "${hex.highlightMed}cc";
        progress-color = "over ${hex.pine}cc";

        border-size = 1;
        border-radius = theme.radius;
        padding = 14;
        default-timeout = 6500;
        ignore-timeout = false;

        "urgency=low" = {
          border-color = "${hex.overlay}cc";
          background-color = "${hex.surface}d9";
          text-color = hex.subtle;
          default-timeout = 4000;
        };
        "urgency=normal" = {
          border-color = "${hex.foam}99";
        };
        "urgency=high" = {
          border-color = hex.love;
          background-color = "${hex.base}f2";
          text-color = hex.rose;
          default-timeout = 0;
        };
        "mode=do-not-disturb" = {
          invisible = true;
        };
      };
    };

    my.hyprland.layerRules = [
      {
        name = "blur-notifications";
        match.namespace = "^notifications$";
        blur = true;
        ignore_alpha = 0.3;
      }
    ];
  };
}
