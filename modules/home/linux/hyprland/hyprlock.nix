{
  lib,
  config,
  ...
}:
let
  hyprCfg = config.my.hyprland;
  cfg = config.my.hyprland.hyprlock;
  theme = config.my.theme;
  inherit (theme) colors;
  rgba = c: a: "rgba(${c}${a})";
  font = theme.fonts.mono.name;
in
{
  options.my.hyprland.hyprlock = {
    enable = (lib.mkEnableOption "Enable hyprlock screen locking for Hyprland sessions.") // {
      default = true;
    };
  };

  config = lib.mkIf (hyprCfg.enable && cfg.enable) {
    programs.hyprlock = {
      enable = true;
      settings = {
        general = {
          immediate_render = true;
          hide_cursor = true;
          ignore_empty_input = true;
        };

        # Frosted glass over the current screen contents.
        background = [
          {
            monitor = "";
            path = "screenshot";
            blur_passes = 3;
            blur_size = 8;
            noise = 1.5e-2;
            contrast = 0.9;
            brightness = 0.6;
            vibrancy = 0.2;
          }
        ];

        input-field = [
          {
            monitor = "";
            size = "340, 56";
            position = "0, -90";
            halign = "center";
            valign = "center";
            outline_thickness = 2;
            dots_size = 0.25;
            dots_spacing = 0.3;
            outer_color = "${rgba colors.iris "ff"} ${rgba colors.foam "ff"} 45deg";
            inner_color = rgba colors.surface "cc";
            font_color = rgba colors.text "ff";
            check_color = "${rgba colors.foam "ff"} ${rgba colors.pine "ff"} 45deg";
            fail_color = rgba colors.love "ff";
            fail_text = "<i>$FAIL ($ATTEMPTS)</i>";
            placeholder_text = ''<span foreground="##${colors.muted}">  password</span>'';
            rounding = theme.radius;
            fade_on_empty = false;
            shadow_passes = 2;
          }
        ];

        label = [
          {
            monitor = "";
            text = ''cmd[update:1000] date +"%I:%M"'';
            color = rgba colors.text "ff";
            font_size = 112;
            font_family = "${font} Bold";
            position = "0, 170";
            halign = "center";
            valign = "center";
            shadow_passes = 2;
          }
          {
            monitor = "";
            text = ''cmd[update:60000] date +"%A, %d %B"'';
            color = rgba colors.subtle "ff";
            font_size = 20;
            font_family = font;
            position = "0, 50";
            halign = "center";
            valign = "center";
          }
          {
            monitor = "";
            text = "  $USER";
            color = rgba colors.iris "ff";
            font_size = 14;
            font_family = font;
            position = "0, -160";
            halign = "center";
            valign = "center";
          }
        ];
      };
    };

    my.hyprland.binds = [
      {
        keys = "${hyprCfg.mod} + SHIFT + X";
        exec = "loginctl lock-session";
      }
    ];

    # hyprlock 0.9.6 aborts when an output disappears under it (the G95C
    # reports DPMS-off as a disconnect; hyprwm/hyprlock#984). Let a fresh
    # hyprlock take over the dead lock instead of needing
    # `hyprctl eval 'hl.clear_crashed_lockscreen()'`.
    my.hyprland.extraConfig.misc.allow_session_lock_restore = true;
  };
}
