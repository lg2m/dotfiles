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
  options.my.zsh.enable = lib.mkEnableOption "zsh with fzf-tab completion, autosuggestions and aliases";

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
      # Faster than zsh-syntax-highlighting and understands more: git/ssh
      # subcommand arguments, missing paths, unknown options.
      fastSyntaxHighlighting.enable = true;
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
        zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|=*' 'l:|=* r:|=*'
        zstyle ':completion:*' list-colors "''${(s.:.)LS_COLORS}"
        zstyle ':completion:*' group-name '''
        # fzf-tab draws the menu and uses these descriptions as group headers.
        zstyle ':completion:*' menu no
        zstyle ':completion:*:descriptions' format '[%d]'
        zstyle ':completion:*:git-checkout:*' sort false
      '';

      defaultKeymap = "emacs";
      initContent = lib.mkMerge [
        # fzf-tab must load after compinit (570) and before anything that
        # wraps widgets: autosuggestions (700), syntax highlighting (1200).
        (lib.mkOrder 600 ''
          source ${pkgs.zsh-fzf-tab}/share/fzf-tab/fzf-tab.plugin.zsh
          # Picks up programs.fzf's themed FZF_DEFAULT_OPTS (my.fzf).
          zstyle ':fzf-tab:*' use-fzf-default-opts yes
          zstyle ':fzf-tab:*' fzf-flags --height=50%
          zstyle ':fzf-tab:*' switch-group '<' '>'
          zstyle ':fzf-tab:*' prefix '''
          # One preview for every command. carapace completes most of them: its
          # context doesn't name the subcommand, $realpath stays empty and
          # $word has a trailing space, so dispatch on the words and group.
          # Process-name entries describe themselves as `name -- pid`. The
          # preview runs under `zsh -c`, which treats `#` as a word: no
          # comments inside it.
          zstyle ':fzf-tab:complete:*' fzf-preview '
            w=''${word%% }
            f=''${realpath:-''${~w}}
            case "$words[1] $words[2]:$group" in
              (git\ (switch|checkout|log|rebase|merge|branch)*) git log --color=always --oneline --graph -20 $w -- ;;
              (git\ (add|diff|restore|reset)*) git diff --color=always -- $w; git diff --cached --color=always -- $w ;;
              (systemctl*) SYSTEMD_COLORS=1 systemctl ''${(M)words:#--user} status -- $w ;;
              ((kill|pkill)*) ps -p ''${''${desc##* }:-$w} -o pid=,user=,etime=,args= ;;
              (*) if [[ -d $f ]]; then eza -1 --color=always --icons=auto -- $f
                  elif [[ -f $f ]]; then bat --color=always --style=numbers --line-range=:200 -- $f
                  elif [[ $group == *(parameter|variable)* ]]; then print -r -- ''${(P)w}
                  fi ;;
            esac'
          zstyle ':fzf-tab:complete:(kill|pkill):*' fzf-flags --height=50% --preview-window=down:3:wrap
        '')
        ''
          bindkey '^[[1;5C' forward-word
          bindkey '^[[1;5D' backward-word
          bindkey '^[[H' beginning-of-line
          bindkey '^[[F' end-of-line
          bindkey '^[[3~' delete-char
        ''
      ];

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
