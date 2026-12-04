{
  pkgs,
  lib,
  config,
  ...
}:
let
  cfg = config.my.ai.opencode;
  inherit (config.my.theme) hex;

  # Role mapping lives in the JSON; the palette (`defs`) comes from my.theme.
  # The JSON predates my.theme and calls love "rose" and rose "rose_light".
  roseTheme = lib.recursiveUpdate (lib.importJSON ./themes/rose-pine.json) {
    defs = {
      inherit (hex)
        base
        surface
        overlay
        muted
        subtle
        text
        pine
        gold
        foam
        iris
        ;
      rose = hex.love;
      rose_light = hex.rose;
      highlight = hex.highlightMed;
    };
  };
in
{
  options.my.ai.opencode = {
    terminal = {
      enable = lib.mkEnableOption "OpenCode terminal client (`opencode`)";
      package = lib.mkPackageOption pkgs "opencode" { };
    };

    desktop = {
      enable = lib.mkEnableOption "OpenCode desktop app";
      package = lib.mkPackageOption pkgs "opencode-desktop" { };
    };
  };

  # Both clients read ~/.config/opencode, so it is written when either is
  # enabled; programs.opencode only installs the terminal client.
  config = lib.mkIf (cfg.terminal.enable || cfg.desktop.enable) {
    programs.opencode = {
      enable = true;
      package = if cfg.terminal.enable then cfg.terminal.package else null;
      themes = {
        rose-pine = roseTheme;
      };
      agents = {
        git-committer = ./agent/git-committer.md;
        docs = ./agent/docs.md;
        security-review = ./agent/security-review.md;
      };
      commands = ./command;
      context = ../agent-context.md;
      # OpenCode 2 terminal settings (cli.json); replaces the v1 tui.json.
      cli = {
        theme.name = "rose-pine";
        mouse = true;
        scroll = {
          speed = 3;
          acceleration = true;
        };
        diffs.view = "auto";
      };
      # The only global config. Project-specific settings (providers, keys,
      # models) go in each repo's .opencode/opencode.json, which is ignored
      # globally by modules/home/common/vcs/git.
      settings = {
        # Nix pins the binary and plugin versions.
        update = "disable";
        share = "disabled";
        formatter = true;
        # Matches agent-context.md: agent work stays inside the project.
        worktree.directory = ".lane/trees";
        permissions = [
          {
            action = "shell";
            resource = "rm -rf *";
            effect = "ask";
          }
        ];
        experimental = {
          background_compaction = true;
          subagent_depth = 2;
          todo = true;
        };
        plugins = [
          "opencode-wakatime@1.4.0"
        ];
      };
    };

    home.packages = [ pkgs.bun ] ++ lib.optional cfg.desktop.enable cfg.desktop.package;
  };
}
