# Rex (Superlogical's terminal multiplexer): the `rex` CLI, a personal server
# as a systemd user service, and the Rex Rune desktop client. Wraps upstream's
# programs.rex / services.rex; set those directly for knobs not exposed here.
{
  lib,
  config,
  pkgs,
  inputs,
  ...
}:
let
  cfg = config.my.rex;

  # `rex skill setup` writes a stub SKILL.md that defers to the installed CLI.
  # Generate it at build time so the skill matches the packaged version and
  # Home Manager owns the file.
  agentSkill =
    pkgs.runCommand "rex-agent-skill" { nativeBuildInputs = [ config.programs.rex.package ]; }
      ''
        export HOME=$TMPDIR
        rex skill setup --autostart=false --agent opencode --color never >/dev/null
        cp -r "$HOME/.agents/skills/rex" $out
      '';
in
{
  imports = [ inputs.rex.homeManagerModules.default ];

  options.my.rex = {
    enable = lib.mkEnableOption "the Rex CLI, its xterm-rex terminfo entry and SSH guard";

    initLua = lib.mkOption {
      type = lib.types.nullOr (lib.types.either lib.types.lines lib.types.path);
      default = null;
      description = "Rex configuration written to ~/.config/rex/init.lua. Null leaves the file unmanaged.";
    };

    server.enable = lib.mkEnableOption "a personal Rex server as the `rex` systemd user service (Linux)";

    client = {
      enable = lib.mkEnableOption "Rex Rune, the unofficial native Linux desktop client for Rex";
      package = lib.mkPackageOption pkgs "rex-rune" { };
    };

    agentSkill.enable = lib.mkEnableOption "Rex's agent skill in ~/.agents/skills (and ~/.claude/skills with Claude Code)";
  };

  config = lib.mkIf cfg.enable (
    lib.mkMerge [
      {
        programs.rex = {
          enable = true;
          config = cfg.initLua;
        };
        services.rex.enable = cfg.server.enable;
      }

      (lib.mkIf cfg.client.enable {
        assertions = [
          {
            assertion = pkgs.stdenv.hostPlatform.isLinux;
            message = "my.rex.client: Rex Rune is published for Linux only.";
          }
        ];
        home.packages = [ cfg.client.package ];
        home.sessionVariables.TERMINAL = lib.getExe cfg.client.package;
      })

      (lib.mkIf cfg.agentSkill.enable {
        home.file = {
          ".agents/skills/rex".source = agentSkill;
        }
        // lib.optionalAttrs config.my.ai.anthropic.claude-code.enable {
          ".claude/skills/rex".source = agentSkill;
        };
      })
    ]
  );
}
