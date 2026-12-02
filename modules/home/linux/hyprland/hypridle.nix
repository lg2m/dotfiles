{
  lib,
  config,
  ...
}:
let
  hyprCfg = config.my.hyprland;
  cfg = config.my.hyprland.hypridle;
  dpms = action: ''hyprctl dispatch 'hl.dsp.dpms({ action = "${action}" })' '';
in
{
  options.my.hyprland.hypridle = {
    enable = (lib.mkEnableOption "Enable hypridle idle management for Hyprland sessions.") // {
      default = true;
    };
  };

  config = lib.mkIf (hyprCfg.enable && cfg.enable) {
    services.hypridle = {
      enable = true;
      settings = {
        general = {
          lock_cmd = "pidof hyprlock || hyprlock";
          before_sleep_cmd = "loginctl lock-session";
          after_sleep_cmd = dpms "enable";
        };
        listener = [
          {
            timeout = 300;
            on-timeout = "loginctl lock-session";
          }
          {
            timeout = 420;
            on-timeout = dpms "disable";
            on-resume = dpms "enable";
          }
        ];
      };
    };
  };
}
