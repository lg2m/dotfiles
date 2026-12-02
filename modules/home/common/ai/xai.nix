{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.my.ai.xai;
in
{
  options.my.ai.xai = {
    grok-build = {
      enable = lib.mkEnableOption "xAI Grok Build coding agent CLI (`grok`)";
      package = lib.mkPackageOption pkgs "grok-build" { };
    };

    bot = {
      enable = lib.mkEnableOption "xAI Grok Bot desktop app (Linux only)";
      package = lib.mkPackageOption pkgs "grok-bot" { };
    };
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.grok-build.enable { home.packages = [ cfg.grok-build.package ]; })
    (lib.mkIf cfg.bot.enable {
      assertions = [
        {
          assertion = pkgs.stdenv.hostPlatform.isLinux;
          message = "my.ai.xai.bot is Linux-only (pkgs/by-name/grok-bot); on macOS install the official app.";
        }
      ];
      home.packages = [ cfg.bot.package ];
    })
  ];
}
