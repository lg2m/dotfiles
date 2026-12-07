# Ladybird, the independent browser (alpha; pkgs/by-name/ladybird-bin).
{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.my.browsers.ladybird;
in
{
  options.my.browsers.ladybird = {
    enable = lib.mkEnableOption "the Ladybird browser";

    package = lib.mkPackageOption pkgs "ladybird-bin" { };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [ cfg.package ];
  };
}
