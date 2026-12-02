{
  lib,
  config,
  pkgs,
  ...
}:
let
  hyprCfg = config.my.hyprland;
  cfg = config.my.hyprland.screencast;

  recordDir = "${config.home.homeDirectory}/Videos/Recordings";

  # Toggle-style recorder on gpu-screen-recorder (hardware encode: NVENC /
  # VA-API, so recording a 5120x1440 desktop doesn't load the CPU).
  #
  # Usage:
  #   screencast region   -> select a region with slurp, then record it
  #   screencast output   -> record the focused monitor
  #   screencast          -> stop the running recording
  #
  # Running it again while a recording is active stops it (SIGINT lets the
  # recorder finalize the file). The pidfile also drives the eww indicator.
  screencast = pkgs.writeShellApplication {
    name = "screencast";
    runtimeInputs = [
      pkgs.gpu-screen-recorder
      pkgs.slurp
      config.wayland.windowManager.hyprland.finalPackage # provides hyprctl
      pkgs.libnotify
      pkgs.coreutils
      pkgs.jq
    ];
    text = ''
      mode="''${1:-}"
      dir="${recordDir}"
      pidfile="''${XDG_RUNTIME_DIR:-/tmp}/screencast.pid"
      mkdir -p "$dir"

      if pid=$(cat "$pidfile" 2>/dev/null) && kill -0 "$pid" 2>/dev/null; then
        kill -INT "$pid"
        exit 0
      fi
      [ -n "$mode" ] || mode=region

      file="$dir/$(date +%Y-%m-%d_%H-%M-%S).mp4"
      args=(-c mp4 -f 60 -q very_high -a default_output -cursor yes -o "$file")

      case "$mode" in
        region)
          # slurp: "X,Y WxH" -> gsr: "WxH+X+Y"
          sel="$(slurp -f '%wx%h+%x+%y')" || exit 1
          args+=(-w region -region "$sel")
          ;;
        output)
          args+=(-w "$(hyprctl activeworkspace -j | jq -r '.monitor')")
          ;;
        *)
          notify-send -a screencast "Screencast" "Unknown mode: $mode"
          exit 1
          ;;
      esac

      notify-send -a screencast "Screencast" "Recording $mode… run again to stop"
      gpu-screen-recorder "''${args[@]}" &
      echo $! >"$pidfile"
      wait $! || true
      rm -f "$pidfile"
      notify-send -a screencast "Screencast" "Saved $file"
    '';
  };
in
{
  options.my.hyprland.screencast = {
    enable = (lib.mkEnableOption "Enable screen recording tooling for Hyprland sessions.") // {
      default = true;
    };
  };

  config = lib.mkIf (hyprCfg.enable && cfg.enable) {
    home.packages = [
      screencast
      pkgs.gpu-screen-recorder
    ];

    my.hyprland.binds = [
      {
        keys = "${hyprCfg.mod} + SHIFT + R";
        exec = "screencast region";
      }
      {
        keys = "${hyprCfg.mod} + ALT + R";
        exec = "screencast output";
      }
    ];
  };
}
