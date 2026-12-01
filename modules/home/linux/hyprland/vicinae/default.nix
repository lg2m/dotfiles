# Vicinae: Raycast-style launcher. Apps, clipboard history, emoji, calculator,
# window switcher, file search and script commands from one keystroke.
# Replaces yofi (launcher) and a separate clipboard-history daemon.
{
  lib,
  config,
  ...
}:
let
  hyprCfg = config.my.hyprland;
  cfg = config.my.hyprland.vicinae;
  theme = config.my.theme;
in
{
  options.my.hyprland.vicinae = {
    enable = lib.mkEnableOption "Vicinae launcher for Hyprland sessions";
  };

  config = lib.mkIf (hyprCfg.enable && cfg.enable) {
    programs.vicinae = {
      enable = true;
      systemd.enable = true;
      settings = {
        telemetry.system_info = false;
        updates.show_notice = false;
        pop_to_root_on_close = true;
        escape_key_behavior = "close_window";
        favicon_service = "twenty";
        keybinding = "default";
        font.normal.family = theme.fonts.sans.name;
        theme.dark = {
          # Vicinae ships rose-pine / rose-pine-moon / rose-pine-dawn.
          inherit (theme) name;
          icon_theme = "Papirus-Dark";
        };
        favorites = [
          "clipboard:history"
        ];
        launcher_window = {
          inherit (theme) opacity;
          material = "blur";
          rounding = theme.radius;
          client_side_decorations = {
            enabled = true;
            border_width = 1;
          };
          layer_shell = {
            enabled = true;
            # 'exclusive' breaks action-panel mouse input on Hyprland.
            keyboard_interactivity = "on_demand";
            layer = "top";
          };
        };
        close_on_focus_loss = true;
      };
    };

    my.hyprland = {
      binds = [
        {
          keys = "${hyprCfg.mod} + SPACE";
          exec = "vicinae toggle";
        }
        {
          keys = "${hyprCfg.mod} + V";
          exec = "vicinae vicinae://launch/clipboard/history";
        }
        {
          keys = "${hyprCfg.mod} + semicolon";
          exec = "vicinae vicinae://launch/vicinae/search-emojis";
        }
        {
          keys = "${hyprCfg.mod} + TAB";
          exec = "vicinae vicinae://launch/wm/switch-windows";
        }
      ];

      layerRules = [
        {
          name = "vicinae-blur";
          match.namespace = "^vicinae$";
          blur = true;
          ignore_alpha = 0;
        }
        {
          name = "vicinae-no-anim";
          match.namespace = "^vicinae$";
          no_anim = true;
        }
      ];
    };
  };
}
