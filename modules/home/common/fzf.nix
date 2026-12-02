{ lib, config, ... }:
let
  cfg = config.my.fzf;
  inherit (config.my.theme) hex;
in
{
  options.my.fzf.enable = lib.mkEnableOption "fzf fuzzy finder, themed from my.theme";

  config = lib.mkIf cfg.enable {
    programs.fzf = {
      changeDirWidget.options = [ "--preview 'eza -la --group-directories-first --icons {}'" ];
      colors = {
        fg = hex.subtle;
        "fg+" = hex.text;
        bg = "-1";
        "bg+" = hex.overlay;
        hl = hex.rose;
        "hl+" = hex.rose;
        border = hex.highlightMed;
        header = hex.pine;
        gutter = "-1";
        spinner = hex.gold;
        info = hex.foam;
        pointer = hex.iris;
        marker = hex.love;
        prompt = hex.subtle;
      };
      defaultOptions = [
        "--height=40%"
        "--layout=reverse"
        "--border=rounded"
        "--info=inline-right"
        "--pointer=▌"
        "--marker=┃"
      ];
      enable = true;
      enableZshIntegration = true;
      fileWidget.options = [ "--preview 'bat --style=numbers --color=always --line-range=:500 {}'" ];
      # Atuin (my.cli) owns Ctrl-R when enabled.
      historyWidget = {
        options = [ "--sort" ];
        command = lib.mkIf config.programs.atuin.enable "";
      };
    };
  };
}
