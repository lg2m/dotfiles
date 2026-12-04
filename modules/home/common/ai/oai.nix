{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.my.ai.oai;
in
{
  options.my.ai.oai = {
    codex = {
      enable = lib.mkEnableOption "OpenAI Codex CLI coding assistant";
      package = lib.mkPackageOption pkgs "codex" { };
    };

    desktop = {
      enable = lib.mkEnableOption "ChatGPT desktop app (chat, Codex app and dots)";
      package = lib.mkPackageOption pkgs "chatgpt" { };
    };

    # Dots are cloud agents with no client of their own. To reach this machine
    # ("Your computer" in the dot's profile), the ChatGPT app must be running.
    dots.enable = lib.mkEnableOption "OpenAI dots local computer access (autostarts the ChatGPT app)";
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.codex.enable {
      home.packages = [ cfg.codex.package ];
      home.file.".codex/AGENTS.md".source = ./agent-context.md;
    })
    (lib.mkIf cfg.desktop.enable { home.packages = [ cfg.desktop.package ]; })
    (lib.mkIf cfg.dots.enable {
      assertions = [
        {
          assertion = cfg.desktop.enable;
          message = "my.ai.oai.dots needs my.ai.oai.desktop: dots reach this computer through the ChatGPT app.";
        }
      ];
      xdg.autostart = {
        enable = true;
        entries = [ "${cfg.desktop.package}/share/applications/chatgpt.desktop" ];
      };
    })
  ];
}
