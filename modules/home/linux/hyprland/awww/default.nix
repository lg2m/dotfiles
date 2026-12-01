{
  lib,
  config,
  pkgs,
  ...
}:
let
  hyprCfg = config.my.hyprland;
  cfg = config.my.hyprland.awww;
  wallpapersDir = ../../../../../wallpapers;

  # `wallpaper next` sets a random wallpaper now; `wallpaper cycle` (the
  # startup loop) does that every intervalSeconds.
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

      case "''${1:-next}" in
        next) set_random ;;
        cycle)
          while :; do
            set_random
            sleep ${toString cfg.intervalSeconds}
          done
          ;;
        *)
          echo "usage: wallpaper [next|cycle]" >&2
          exit 1
          ;;
      esac
    '';
  };
in
{
  options.my.hyprland.awww = {
    enable = (lib.mkEnableOption "Enable awww wallpaper management for Hyprland sessions.") // {
      default = true;
    };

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
    home.packages = [
      pkgs.awww
      wallpaper
    ];

    xdg.configFile."hypr/wallpapers".source = wallpapersDir;

    my.hyprland = {
      startup = [
        "${pkgs.awww}/bin/awww-daemon --no-cache"
        "${lib.getExe wallpaper} cycle"
      ];
      binds = [
        {
          keys = "${hyprCfg.mod} + W";
          exec = "${lib.getExe wallpaper} next";
        }
      ];
    };
  };
}
