{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.my.ai.anthropic;
in
{
  options.my.ai.anthropic = {
    claude-code = {
      enable = lib.mkEnableOption "Anthropic Claude Code coding assistant";
      package = lib.mkPackageOption pkgs "claude-code" { };
    };
  };

  config = lib.mkIf cfg.claude-code.enable {
    home.packages = [ cfg.claude-code.package ];
    home.file.".claude/CLAUDE.md".source = ./agent-context.md;
  };
}
