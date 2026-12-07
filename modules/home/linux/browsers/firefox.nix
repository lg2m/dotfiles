# Firefox through Home Manager's programs.firefox.
{
  lib,
  config,
  ...
}:
let
  cfg = config.my.browsers.firefox;
in
{
  options.my.browsers.firefox.enable = lib.mkEnableOption "the Firefox browser";

  config = lib.mkIf cfg.enable {
    programs.firefox = {
      enable = true;
      # Existing profiles live here; the XDG path is only the default from
      # home.stateVersion 26.05.
      configPath = ".mozilla/firefox";
    };
  };
}
