# Day-to-day CLI tools beyond the coreutils replacements in profiles/home/base.
# Everything here works on Linux and macOS.
{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.my.cli;
  inherit (config.my.theme) hex;
in
{
  options.my.cli = {
    enable = lib.mkEnableOption "modern CLI tooling (atuin, carapace, television, nix-index/comma, nix-your-shell, btop, hwatch, gomi, ...)";

    dev = lib.mkEnableOption "developer tools (worktrunk, serie, tuicr, lazydocker, dive, abtop)";
  };

  config = lib.mkIf cfg.enable (
    lib.mkMerge [
      {
        programs = {
          # Shell history in SQLite: fuzzy Ctrl-R with cwd/host/exit-code
          # filters. Up-arrow stays with zsh's substring search.
          atuin = {
            enable = true;
            enableZshIntegration = true;
            flags = [ "--disable-up-arrow" ];
            settings = {
              style = "compact";
              inline_height = 20;
              show_preview = true;
              filter_mode_shell_up_key_binding = "session";
              search_mode = "fuzzy";
              enter_accept = false;
              update_check = false;
              auto_sync = false;
            };
          };

          # Completions for ~1000 CLIs (kubectl, aws, gh, docker, ...).
          carapace = {
            enable = true;
            enableZshIntegration = true;
          };

          # `, <cmd>` runs anything in nixpkgs; command-not-found suggests
          # packages. Both read the prebuilt weekly database from the
          # nix-index-database input, so nothing is indexed on this machine.
          nix-index = {
            enable = true;
            enableZshIntegration = true;
            package = pkgs.nix-index-with-db;
          };

          # Keep zsh inside `nix develop` and `nix shell` instead of dropping
          # into bash, which has no autosuggestions or history search.
          nix-your-shell = {
            enable = true;
            enableZshIntegration = true;
          };

          # `tv nix-search-tv`: fuzzy search over nixpkgs, NixOS and Home
          # Manager options.
          nix-search-tv.enable = true;

          # Fuzzy finder with built-in channels (files, git, env, docker, ...).
          # No shell integration: it rebinds Ctrl-R/Ctrl-T over atuin and fzf.
          television = {
            enable = true;
            enableZshIntegration = false;
          };

          # `watch` that keeps every run: diff view (d), scroll back through
          # history (arrows / mouse).
          hwatch = {
            enable = true;
            extraArgs = [
              "--color"
              "--no-help-banner"
            ];
          };

          btop = {
            enable = true;
            settings = {
              color_theme = "rose-pine";
              theme_background = false;
              truecolor = true;
              rounded_corners = true;
              vim_keys = true;
              update_ms = 1000;
            };
            themes.rose-pine = ''
              theme[main_bg]="${hex.base}"
              theme[main_fg]="${hex.text}"
              theme[title]="${hex.text}"
              theme[hi_fg]="${hex.love}"
              theme[selected_bg]="${hex.overlay}"
              theme[selected_fg]="${hex.foam}"
              theme[inactive_fg]="${hex.muted}"
              theme[graph_text]="${hex.subtle}"
              theme[meter_bg]="${hex.overlay}"
              theme[proc_misc]="${hex.iris}"
              theme[cpu_box]="${hex.highlightMed}"
              theme[mem_box]="${hex.highlightMed}"
              theme[net_box]="${hex.highlightMed}"
              theme[proc_box]="${hex.highlightMed}"
              theme[div_line]="${hex.highlightMed}"
              theme[temp_start]="${hex.foam}"
              theme[temp_mid]="${hex.gold}"
              theme[temp_end]="${hex.love}"
              theme[cpu_start]="${hex.foam}"
              theme[cpu_mid]="${hex.iris}"
              theme[cpu_end]="${hex.love}"
              theme[free_start]="${hex.pine}"
              theme[free_mid]="${hex.foam}"
              theme[free_end]="${hex.foam}"
              theme[cached_start]="${hex.iris}"
              theme[cached_mid]="${hex.iris}"
              theme[cached_end]="${hex.rose}"
              theme[available_start]="${hex.gold}"
              theme[available_mid]="${hex.gold}"
              theme[available_end]="${hex.rose}"
              theme[used_start]="${hex.rose}"
              theme[used_mid]="${hex.love}"
              theme[used_end]="${hex.love}"
              theme[download_start]="${hex.pine}"
              theme[download_mid]="${hex.foam}"
              theme[download_end]="${hex.iris}"
              theme[upload_start]="${hex.gold}"
              theme[upload_mid]="${hex.rose}"
              theme[upload_end]="${hex.love}"
              theme[process_start]="${hex.foam}"
              theme[process_mid]="${hex.iris}"
              theme[process_end]="${hex.love}"
            '';
          };
        };

        home.packages =
          with pkgs;
          [
            comma-with-db
            duf # df with a table
            gomi # trash can for `del`; `gomi --restore` to get files back
            gping # ping graph
            jless # JSON viewer
            tlrc # tldr pages
          ]
          # TUI for systemd units with their journal alongside.
          ++ lib.optionals stdenv.hostPlatform.isLinux [ isd ];

        # A separate name, not `rm`: agents and pasted commands rely on rm's
        # flags and its permanence.
        programs.zsh.shellAliases.del = "gomi";
      }

      (lib.mkIf cfg.dev {
        # `wt`: one worktree per branch or agent, with switch, list and merge.
        programs.worktrunk = {
          enable = true;
          enableZshIntegration = true;
        };

        home.packages =
          with pkgs;
          [
            serie # git graph TUI
            tuicr # review diffs (agent changes) before committing
            abtop # top for running AI agents
          ]
          ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
            lazydocker
            dive
          ];
      })
    ]
  );
}
