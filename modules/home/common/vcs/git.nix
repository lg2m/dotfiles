{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.my.vcs.git;
  id = config.my.identity;
  reposDir = "${config.home.homeDirectory}/Development/repos";
in
{
  options.my.vcs.git.enable = lib.mkEnableOption "Git version control configuration";

  config = lib.mkIf cfg.enable {
    # Replace the hand-written ignore file that predates programs.git.ignores.
    xdg.configFile."git/ignore".force = true;

    home.packages = with pkgs; [
      difftastic
    ];

    programs = {
      delta.enable = false;
      git = {
        enable = true;
        includes = lib.mapAttrsToList (prefix: email: {
          condition = "gitdir:${reposDir}/${prefix}";
          contents.user.email = email;
        }) id.gitIncludes;
        lfs.enable = true;
        # Per-machine agent settings that may hold credentials.
        ignores = [
          "**/.claude/settings.local.json"
          ".opencode/opencode.json"
          ".opencode/opencode.jsonc"
          # Agent worktrees and scratch (modules/home/common/ai/agent-context.md).
          "/.lane/"
        ];
        settings = {
          "difftool \"difftastic\"".cmd =
            "difft --color=auto --background=dark --width=200 \"$LOCAL\" \"$REMOTE\"";
          difftool.prompt = false;
          diff = {
            tool = "difftastic";
            algorithm = "histogram";
          };
          branch.sort = "-committerdate";
          fetch.prune = true;
          init.defaultBranch = "main";
          # Show the common ancestor in conflicts, and replay a resolution
          # already made once.
          merge.conflictStyle = "zdiff3";
          rerere.enabled = true;
          pull.rebase = true;
          # pull.rebase refuses a dirty tree otherwise.
          rebase.autoStash = true;
          push.autoSetupRemote = true;
          user = {
            inherit (id) email;
            name = id.fullName;
          };
        };
      };
    };
  };
}
