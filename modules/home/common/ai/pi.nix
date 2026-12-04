{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.my.ai.pi;
in
{
  options.my.ai.pi = {
    enable = lib.mkEnableOption "Pi coding agent CLI";
    package = lib.mkPackageOption pkgs "pi-coding-agent" { };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [ cfg.package ];
    home.file.".pi/agent/AGENTS.md".source = ./agent-context.md;
  };
}
