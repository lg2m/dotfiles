# Wallpapers: the awww daemon (Home Manager service) plus a timer that picks
# a random image from ~/.config/hypr/wallpapers every intervalSeconds.
{
  lib,
  config,
  pkgs,
  ...
}:
let
  hyprCfg = config.my.hyprland;
  cfg = config.my.hyprland.awww;
  wallpapersDir = ../../../../wallpapers;

  # `wallpaper` sets a random wallpaper, never repeating the current one.
  wallpaper = pkgs.writeShellApplication {
    name = "wallpaper";
    runtimeInputs = [
      pkgs.awww
      pkgs.coreutils
      pkgs.findutils
    ];
    text = ''
      wallpapers_dir="${config.xdg.configHome}/hypr/wallpapers"

      wait_for_daemon() {
        for _ in $(seq 1 100); do
          awww query >/dev/null 2>&1 && return 0
          sleep 0.1
        done
        return 1
      }

      set_random() {
        current="$(awww query 2>/dev/null | sed -n 's/.*image: //p' | head -n1)"
        img="$(find -L "$wallpapers_dir" -type f \
          \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' -o -iname '*.gif' \) \
          ! -name "$(basename "''${current:-none}")" | shuf -n 1)"
        [ -n "$img" ] || return 0
        awww img "$img" \
          --transition-type ${cfg.transitionType} \
          --transition-duration ${toString cfg.transitionDuration} \
          --transition-fps ${toString cfg.transitionFps} \
          --transition-pos "$(shuf -n1 -e top-left top-right bottom-left bottom-right center)"
      }

      wait_for_daemon || exit 0
      set_random
    '';
  };
in
{
  options.my.hyprland.awww = {
    enable = lib.mkEnableOption "awww wallpaper management for Hyprland sessions";

    intervalSeconds = lib.mkOption {
      type = lib.types.int;
      default = 900;
      description = "Seconds between automatic wallpaper changes.";
    };

    transitionType = lib.mkOption {
      type = lib.types.str;
      default = "grow";
      description = "awww transition (`simple`, `fade`, `wipe`, `grow`, `outer`, `wave`, `random`, ...).";
    };

    transitionDuration = lib.mkOption {
      type = lib.types.float;
      default = 1.6;
      description = "Transition duration in seconds for wallpaper changes.";
    };

    transitionFps = lib.mkOption {
      type = lib.types.int;
      default = 144;
      description = "Transition frame rate (match or stay under the monitor refresh rate).";
    };
  };

  config = lib.mkIf (hyprCfg.enable && cfg.enable) {
    home.packages = [ wallpaper ];

    xdg.configFile."hypr/wallpapers".source = wallpapersDir;

    services.awww = {
      enable = true;
      extraArgs = [ "--no-cache" ];
    };

    systemd.user = {
      services.wallpaper = {
        Unit = {
          Description = "Random wallpaper";
          After = [ "awww.service" ];
          Requisite = [ "awww.service" ];
        };
        Service = {
          Type = "oneshot";
          ExecStart = lib.getExe wallpaper;
        };
      };

      # OnActiveSec fires once when the session starts; OnUnitActiveSec repeats.
      timers.wallpaper = {
        Unit = {
          Description = "Rotate the wallpaper every ${toString cfg.intervalSeconds}s";
          PartOf = [ config.wayland.systemd.target ];
        };
        Timer = {
          OnActiveSec = "2s";
          OnUnitActiveSec = "${toString cfg.intervalSeconds}s";
        };
        Install.WantedBy = [ config.wayland.systemd.target ];
      };
    };

    my.hyprland.binds = [
      {
        keys = "${hyprCfg.mod} + W";
        exec = lib.getExe wallpaper;
      }
    ];
  };
}
