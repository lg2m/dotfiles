{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.my.pipewire;
in
{
  options.my.pipewire = {
    enable = lib.mkEnableOption "Enable Pipewire Audio & Video service.";

    goxlr = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Enable the unofficial GoXLR App replacement for Linux.
      '';
    };

    pavucontrol = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Install the pavucontrol GTK mixer.";
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages =
      with pkgs;
      [
        pulseaudio
        pamixer
        # provides `pw-jack`; run JACK clients as `pw-jack <app>`
        config.services.pipewire.package.jack
      ]
      ++ lib.optional cfg.pavucontrol pavucontrol;

    security.rtkit.enable = true;

    services = {
      goxlr-utility.enable = cfg.goxlr;
      pipewire = {
        alsa.enable = true;
        alsa.support32Bit = true;
        enable = true;
        pulse.enable = true;
      };
    };
  };
}
