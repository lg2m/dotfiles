{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.my.helix;
  # rose-pine-moon -> rose_pine_moon (helix ships every variant)
  theme = builtins.replaceStrings [ "-" ] [ "_" ] config.my.theme.name;
in
{
  options.my.helix.enable = lib.mkEnableOption "Helix editor, themed from my.theme";

  config = lib.mkIf cfg.enable {
    programs = {
      helix = {
        enable = true;
        defaultEditor = true;
        # One server per language: helix starts every server its defaults list
        # (nil and nixd, taplo and tombi) when more than one is installed.
        languages.language = [
          {
            name = "git-commit";
            soft-wrap.enable = true;
          }
          {
            name = "nix";
            language-servers = [ "nixd" ];
            formatter = {
              command = lib.getExe pkgs.nixfmt;
              args = [ "-" ];
            };
            auto-format = true;
          }
          {
            name = "toml";
            language-servers = [ "tombi" ];
          }
        ];
        settings = {
          editor = {
            auto-completion = true;
            auto-format = true;
            bufferline = "multiple";
            completion-replace = true;
            completion-timeout = 100;
            cursorline = true;
            cursor-shape = {
              normal = "block";
              insert = "bar";
              select = "block";
            };
            idle-timeout = 100;
            indent-guides.render = true;
            line-number = "relative";
            lsp = {
              display-inlay-hints = true;
            };
            middle-click-paste = false;
            path-completion = true;
            rulers = [
              80
              100
            ];
            soft-wrap.enable = false;
            statusline = {
              left = [
                "mode"
                "spinner"
              ];
              center = [
                "file-name"
                "read-only-indicator"
                "file-modification-indicator"
              ];
            };
          };
          keys = {
            normal = {
              pageup = "half_page_up";
              pagedown = "half_page_down";
              "C-s" = ":write";
              "C-q" = ":quit";
            };
          };
          inherit theme;
        };
      };
    };
  };
}
