# Helium, a Chromium fork (pkgs/by-name/helium-browser), with extensions.
{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.my.browsers.helium;

  ext = {
    onepassword = "aeblfdkhhhdcdjpifhhbdiojplfjncoa";
    keeper = "bfogiafebfohielmmehodmfbbebbbpei";
    darkreader = "eimadpbcbfnmbkopoojfekhnkhdbieeh";
    reactdev = "fmkadmapgofadopljbjfkapdkoienihi";
  };
in
{
  options.my.browsers.helium = {
    enable = lib.mkEnableOption "the Helium browser";

    package = lib.mkPackageOption pkgs "helium-browser" { };

    extensions = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [
        ext.onepassword
        ext.keeper
        ext.darkreader
        ext.reactdev
      ];
      description = "Chromium extension IDs to install.";
    };

    wayland = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Prefer Wayland/Ozone flags for Helium.";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.chromium = {
      enable = true;
      inherit (cfg) package extensions;

      # commandLineArgs = lib.optionals cfg.wayland [
      #   "--ozone-platform=wayland"
      #   "--enable-features=UseOzonePlatform,WaylandWindowDecorations"
      # ];
    };
  };
}
