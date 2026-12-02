# Look and feel: hl.config defaults, curves and animations. Everything visual
# derives from my.theme so the compositor matches the bar, notifications and
# launcher.
{
  lib,
  config,
  ...
}:
let
  cfg = config.my.hyprland;
  theme = config.my.theme;
  c = theme.colors;
  rgba = color: alpha: "rgba(${color}${alpha})";

  bezier = name: p1: p2: {
    _args = [
      name
      {
        type = "bezier";
        points = [
          p1
          p2
        ];
      }
    ];
  };

  spring = name: params: {
    _args = [
      name
      ({ type = "spring"; } // params)
    ];
  };

  anim =
    leaf: speed: curve: style:
    {
      inherit leaf speed;
      enabled = true;
    }
    // (if curve == "snappy" then { spring = curve; } else { bezier = curve; })
    // lib.optionalAttrs (style != null) { inherit style; };
in
{
  config = lib.mkIf cfg.enable {
    my.hyprland.settings = lib.mapAttrsRecursive (_: lib.mkDefault) {
      general = {
        gaps_in = theme.gap / 2;
        gaps_out = theme.gap * 2;
        border_size = 2;
        col = {
          active_border = {
            colors = [
              (rgba c.iris "ff")
              (rgba c.foam "ff")
            ];
            angle = 45;
          };
          inactive_border = rgba c.highlightMed "aa";
        };
        resize_on_border = true;
        inherit (cfg) layout;
      };

      decoration = {
        rounding = theme.radius;
        rounding_power = 2;
        dim_special = 0.3;
        shadow = {
          enabled = true;
          range = 24;
          render_power = 3;
          color = rgba "000000" "55";
          color_inactive = rgba "000000" "22";
        };
        blur = {
          enabled = true;
          size = 6;
          passes = 3;
          noise = 2.0e-2;
          vibrancy = 0.17;
          popups = true;
          special = true;
          xray = false;
        };
      };

      animations.enabled = true;

      scrolling = {
        # Two 50% columns on 32:9 is two 16:9 windows; cycle with SUPER+R.
        column_width = 0.5;
        fullscreen_on_one_column = false;
        focus_fit_method = 1;
        explicit_column_widths = "0.333, 0.5, 0.667, 1.0";
      };

      dwindle.preserve_split = true;

      input = {
        follow_mouse = 1;
        sensitivity = 0;
      };

      cursor = {
        no_hardware_cursors = 1;
        warp_on_monitor_change = true;
      };

      misc = {
        force_default_wallpaper = 0;
        disable_hyprland_logo = true;
        disable_splash_rendering = true;
        focus_on_activate = true;
        animate_manual_resizes = true;
        animate_mouse_windowdragging = true;
      };

      binds.movefocus_cycles_fullscreen = true;
    };

    wayland.windowManager.hyprland.settings = {
      curve = [
        (bezier "easeOutQuint" [ 0.23 1 ] [ 0.32 1 ])
        (bezier "almostLinear" [ 0.5 0.5 ] [ 0.75 1 ])
        (bezier "quick" [ 0.15 0 ] [ 0.1 1 ])
        (spring "snappy" {
          mass = 1;
          stiffness = 280;
          damping = 26;
        })
      ];

      animation = [
        (anim "global" 8 "easeOutQuint" null)
        (anim "border" 5 "easeOutQuint" null)
        (anim "windows" 4.5 "snappy" null)
        (anim "windowsIn" 4 "snappy" "popin 87%")
        (anim "windowsOut" 1.5 "almostLinear" "popin 87%")
        (anim "windowsMove" 4 "snappy" null)
        (anim "fade" 3 "quick" null)
        (anim "fadeIn" 1.7 "almostLinear" null)
        (anim "fadeOut" 1.5 "almostLinear" null)
        (anim "layers" 3.8 "easeOutQuint" null)
        (anim "layersIn" 4 "easeOutQuint" "fade")
        (anim "layersOut" 1.5 "almostLinear" "fade")
        (anim "workspaces" 4 "snappy" "slidefade 15%")
        (anim "specialWorkspace" 4 "snappy" "slidefadevert 20%")
      ];
    };
  };
}
