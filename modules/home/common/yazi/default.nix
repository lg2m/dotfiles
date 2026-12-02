# Yazi file manager. Colours come from my.theme twice over: the flavor
# (./flavor.toml.in, UI chrome) and the icon table (./icons.toml, data only).
{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.my.yazi;
  theme = config.my.theme;
  inherit (theme) hex;

  # Rosé Pine flavor rendered from my.theme; previews use the matching
  # upstream tmTheme (same one bat uses).
  flavor = pkgs.runCommand "${theme.name}.yazi" { } ''
    mkdir $out
    cp ${theme.tmTheme} $out/tmtheme.xml
    cp ${
      pkgs.replaceVars ./flavor.toml.in (
        removeAttrs hex [
          "overlay"
          "highlightMed"
        ]
      )
    } $out/flavor.toml
  '';

  # icons.toml stores role names (`fg = "gold"`); resolve them to hex here.
  # Prepending keeps Yazi's built-in set as the fallback for anything new.
  icons =
    let
      data = lib.importTOML ./icons.toml;
      paint = rule: rule // { fg = hex.${rule.fg}; };
      rules = lib.mapAttrsToList (name: rule: paint (rule // { inherit name; }));
    in
    {
      prepend_files = rules data.files;
      prepend_exts = rules data.exts;
      conds = map paint data.conds;
    };

  piped = cmd: "piper -- ${cmd}";
in
{
  options.my.yazi.enable = lib.mkEnableOption "yazi terminal file manager";

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.ouch
    ]
    ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.wl-clipboard-rs ];

    programs.yazi = {
      enable = true;
      enableZshIntegration = true;
      shellWrapperName = "y";

      # Previewers shell out to these; keep them on yazi's PATH only.
      extraPackages = with pkgs; [
        bat
        eza
        glow
        ouch
      ];

      plugins = with pkgs.yaziPlugins; {
        inherit mount ouch piper;
        full-border = {
          package = full-border;
          setup = true;
        };
        starship = {
          package = starship;
          setup = true;
        };
      };

      # zoxide ships with yazi (not a plugin package); keep its db updated.
      initLua = ''
        require("zoxide"):setup({ update_db = true })
      '';

      flavors.${theme.name} = flavor;

      keymap.mgr.prepend_keymap = [
        {
          on = "M";
          run = "plugin mount";
          desc = "Mount drives";
        }
      ];

      settings = {
        mgr = {
          ratio = [
            2
            3
            4
          ];
          show_hidden = false;
          show_symlink = true;
          sort_by = "mtime";
          sort_reverse = true;
          sort_dir_first = true;
          linemode = "permissions";
        };

        plugin.prepend_previewers = [
          {
            url = "*/";
            run = piped ''eza -TL=2 --color=always --icons=always --group-directories-first --no-quotes -a "$1"'';
          }
          # Yazi strips the `x-` prefix before matching (application/x-tar → application/tar).
          {
            mime = "application/{*zip,tar,bzip2,7z*,rar,xz,zstd,java-archive}";
            run = "ouch";
          }
          {
            url = "*.md";
            run = piped ''CLICOLOR_FORCE=1 glow -w=$w -s=dark "$1"'';
          }
          {
            url = "*.csv";
            run = piped ''bat -p --color=always "$1"'';
          }
        ];
      };

      theme = {
        flavor.dark = theme.name;
        icon = icons;
      };
    };
  };
}
