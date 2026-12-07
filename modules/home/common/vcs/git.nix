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
      # `git absorb --and-rebase`: fold staged fixes into the commits they fix.
      git-absorb
    ];

    programs = {
      # Syntax-aware merge driver: resolves conflicts git's line merge can't,
      # such as two agent branches adding entries to the same list.
      # `mergiraf=0 git ...` falls back to git's own merge. jj ships a
      # mergiraf tool already (`jj resolve --tool mergiraf`); its default
      # merge editor stays as is.
      mergiraf = {
        enable = true;
        enableGitIntegration = true;
        enableJujutsuIntegration = false;
      };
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
          # Show the common ancestor in conflicts (mergiraf sets diff3: it
          # can't reconstruct the base from zdiff3), and replay a resolution
          # already made once.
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
