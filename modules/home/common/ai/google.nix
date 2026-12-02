{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.my.ai.google.antigravity;
in
{
  options.my.ai.google.antigravity = {
    app = {
      enable = lib.mkEnableOption "Google Antigravity desktop app";
      package = lib.mkPackageOption pkgs "antigravity-hub" {
        example = "antigravity-ide";
      };
    };

    cli = {
      enable = lib.mkEnableOption "Google Antigravity CLI (`agy`)";
      package = lib.mkPackageOption pkgs "antigravity-cli" { };
    };
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.app.enable { home.packages = [ cfg.app.package ]; })
    (lib.mkIf cfg.cli.enable { home.packages = [ cfg.cli.package ]; })
  ];
}
