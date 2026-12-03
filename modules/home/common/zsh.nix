{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.my.zsh;
  copy = if pkgs.stdenv.hostPlatform.isDarwin then "pbcopy" else "wl-copy";
in
{
  options.my.zsh.enable = lib.mkEnableOption "zsh with completion, autosuggestions and aliases";

  # No oh-my-zsh: its theme was overridden by starship and its plugins
  # duplicated HM integrations (direnv, fzf, zoxide, starship). The options and
  # the handful of OMZ aliases actually used (from shell history) live here.
  config = lib.mkIf cfg.enable {
    programs.zsh = {
      enable = true;
      enableCompletion = true;
      autosuggestion = {
        enable = true;
        strategy = [
          "history"
          "completion"
        ];
      };
      syntaxHighlighting = {
        enable = true;
        highlighters = [
          "main"
          "brackets"
        ];
      };
      # NixOS /etc/zinputrc puts the terminal in application mode, where Up is
      # ^[OA; Home Manager binds only ^[[A by default.
      historySubstringSearch = {
        enable = true;
        searchUpKey = [
          "^[[A"
          "^[OA"
        ];
        searchDownKey = [
          "^[[B"
          "^[OB"
        ];
      };

      history = {
        size = 100000;
        save = 100000;
        ignoreDups = true;
        ignoreSpace = true;
        expireDuplicatesFirst = true;
        share = true;
        extended = true;
      };

      autocd = true;
      setOptions = [
        "AUTO_PUSHD"
        "PUSHD_IGNORE_DUPS"
        "PUSHD_MINUS"
        "INTERACTIVE_COMMENTS"
        "COMPLETE_IN_WORD"
        "ALWAYS_TO_END"
        "NO_FLOW_CONTROL"
        "HIST_VERIFY"
      ];

      completionInit = ''
        autoload -Uz compinit && compinit
        zstyle ':completion:*' menu select
        zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|=*' 'l:|=* r:|=*'
        zstyle ':completion:*' list-colors "''${(s.:.)LS_COLORS}"
        zstyle ':completion:*' group-name '''
        zstyle ':completion:*:descriptions' format '%F{magenta}-- %d --%f'
      '';

      defaultKeymap = "emacs";
      initContent = ''
        bindkey '^[[1;5C' forward-word
        bindkey '^[[1;5D' backward-word
        bindkey '^[[H' beginning-of-line
        bindkey '^[[F' end-of-line
        bindkey '^[[3~' delete-char
      '';

      shellAliases = {
        # List dir content
        l = "eza -lah";
        la = "eza -la --group-directories-first";
        ll = "eza -l --group-directories-first";
        lt = "eza -T --git-ignore";

        # Replacements. Only names whose flags stay compatible: aliasing find,
        # grep, du or ps breaks pasted commands and agent shell snapshots.
        cat = "bat";
        top = "btop";

        # git / k8s (the oh-my-zsh aliases in use)
        g = "git";
        ga = "git add";
        gaa = "git add --all";
        gc = "git commit --verbose";
        gca = "git commit --verbose --all";
        gst = "git status";
        gwt = "git worktree";
        wt = "git worktree";
        k = "kubectl";

        # zoxide runs as `cd` (my.zoxide); keep the old name working.
        z = "cd";

        # Navigation (autocd handles bare `..`)
        "..." = "../..";
        "...." = "../../..";
        "-" = "cd -";

        # Utils
        c = "clear";
        h = "history";
        md = "mkdir -p";

        # Clipboard helpers
        cdp = "pwd | ${copy}";
        cfp = ''(){ readlink -f "$1" | ${copy} }'';

        # Directory creation
        mk = ''() { mkdir -p -- "$1" && cd -- "$1" }'';

        # Misc
        devctl = "${config.home.homeDirectory}/Development/tools/devctl.sh";
      };
    };
  };
}
