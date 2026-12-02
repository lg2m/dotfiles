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
      flavors.${theme.name} = flavor;
      initLua = builtins.readFile ./config/init.lua;
      plugins = with pkgs.yaziPlugins; {
        inherit full-border;
        inherit starship;
        inherit mount;
        inherit ouch;
        inherit piper;
      };
      keymap = {
        mgr = {
          prepend_keymap = [
            {
              on = "M";
              run = "plugin mount";
              desc = "Mount drives";
            }
          ];
        };
      };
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
          sort_dirs_first = true;
          linemode = "permissions";
        };
        plugin = {
          prepend_previewers = [
            # directory previewer
            {
              url = "*/";
              run = ''piper -- eza -TL=2 --color=always --icons=always --group-directories-first --no-quotes -a "$1"'';
            }
            # archive previewers
            {
              mime = "application/*zip";
              run = "ouch";
            }
            {
              mime = "application/x-tar";
              run = "ouch";
            }
            {
              mime = "application/x-bzip2";
              run = "ouch";
            }
            {
              mime = "application/x-7z-compressed";
              run = "ouch";
            }
            {
              mime = "application/x-rar";
              run = "ouch";
            }
            {
              mime = "application/x-xz";
              run = "ouch";
            }
            {
              mime = "application/xz";
              run = "ouch";
            }
            # markdown with glow
            {
              url = "*.md";
              run = ''
                piper -- CLICOLOR_FORCE=1 glow -w=$w -s=dark "$1"
              '';
            }
            # csv
            {
              url = "*.csv";
              run = ''piper -- bat -p --color=always "$1"'';
            }
          ];
        };
      };
      shellWrapperName = "y";
      theme = {
        flavor.dark = theme.name;
        files = [
          {
            name = ".babelrc";
            text = "";
            fg = hex.gold;
          }
          {
            name = ".bash_profile";
            text = "";
            fg = hex.gold;
          }
          {
            name = ".bashrc";
            text = "";
            fg = hex.gold;
          }
          {
            name = ".clang-format";
            text = "";
            fg = hex.muted;
          }
          {
            name = ".clang-tidy";
            text = "";
            fg = hex.muted;
          }
          {
            name = ".codespellrc";
            text = "󰓆";
            fg = hex.gold;
          }
          {
            name = ".condarc";
            text = "";
            fg = hex.gold;
          }
          {
            name = ".dockerignore";
            text = "󰡨";
            fg = hex.pine;
          }
          {
            name = ".ds_store";
            text = "";
            fg = hex.highlightLow;
          }
          {
            name = ".editorconfig";
            text = "";
            fg = hex.text;
          }
          {
            name = ".env";
            text = "";
            fg = hex.gold;
          }
          {
            name = ".eslintignore";
            text = "";
            fg = hex.pine;
          }
          {
            name = ".eslintrc";
            text = "";
            fg = hex.pine;
          }
          {
            name = ".git-blame-ignore-revs";
            text = "";
            fg = hex.love;
          }
          {
            name = ".gitattributes";
            text = "";
            fg = hex.love;
          }
          {
            name = ".gitconfig";
            text = "";
            fg = hex.love;
          }
          {
            name = ".gitignore";
            text = "";
            fg = hex.love;
          }
          {
            name = ".gitlab-ci.yml";
            text = "";
            fg = hex.love;
          }
          {
            name = ".gitmodules";
            text = "";
            fg = hex.love;
          }
          {
            name = ".gtkrc-2.0";
            text = "";
            fg = hex.text;
          }
          {
            name = ".gvimrc";
            text = "";
            fg = hex.gold;
          }
          {
            name = ".justfile";
            text = "";
            fg = hex.text;
          }
          {
            name = ".luacheckrc";
            text = "";
            fg = hex.pine;
          }
          {
            name = ".luaurc";
            text = "";
            fg = hex.pine;
          }
          {
            name = ".mailmap";
            text = "󰊢";
            fg = hex.love;
          }
          {
            name = ".nanorc";
            text = "";
            fg = hex.pine;
          }
          {
            name = ".npmignore";
            text = "";
            fg = hex.love;
          }
          {
            name = ".npmrc";
            text = "";
            fg = hex.love;
          }
          {
            name = ".nuxtrc";
            text = "󱄆";
            fg = hex.gold;
          }
          {
            name = ".nvmrc";
            text = "";
            fg = hex.gold;
          }
          {
            name = ".pre-commit-config.yaml";
            text = "󰛢";
            fg = hex.gold;
          }
          {
            name = ".prettierignore";
            text = "";
            fg = hex.pine;
          }
          {
            name = ".prettierrc";
            text = "";
            fg = hex.pine;
          }
          {
            name = ".prettierrc.cjs";
            text = "";
            fg = hex.pine;
          }
          {
            name = ".prettierrc.js";
            text = "";
            fg = hex.pine;
          }
          {
            name = ".prettierrc.json";
            text = "";
            fg = hex.pine;
          }
          {
            name = ".prettierrc.json5";
            text = "";
            fg = hex.pine;
          }
          {
            name = ".prettierrc.mjs";
            text = "";
            fg = hex.pine;
          }
          {
            name = ".prettierrc.toml";
            text = "";
            fg = hex.pine;
          }
          {
            name = ".prettierrc.yaml";
            text = "";
            fg = hex.pine;
          }
          {
            name = ".prettierrc.yml";
            text = "";
            fg = hex.pine;
          }
          {
            name = ".pylintrc";
            text = "";
            fg = hex.text;
          }
          {
            name = ".settings.json";
            text = "";
            fg = hex.pine;
          }
          {
            name = ".SRCINFO";
            text = "󰣇";
            fg = hex.pine;
          }
          {
            name = ".vimrc";
            text = "";
            fg = hex.gold;
          }
          {
            name = ".Xauthority";
            text = "";
            fg = hex.love;
          }
          {
            name = ".xinitrc";
            text = "";
            fg = hex.love;
          }
          {
            name = ".Xresources";
            text = "";
            fg = hex.love;
          }
          {
            name = ".xsession";
            text = "";
            fg = hex.love;
          }
          {
            name = ".zprofile";
            text = "";
            fg = hex.gold;
          }
          {
            name = ".zshenv";
            text = "";
            fg = hex.gold;
          }
          {
            name = ".zshrc";
            text = "";
            fg = hex.gold;
          }
          {
            name = "_gvimrc";
            text = "";
            fg = hex.gold;
          }
          {
            name = "_vimrc";
            text = "";
            fg = hex.gold;
          }
          {
            name = "AUTHORS";
            text = "";
            fg = hex.pine;
          }
          {
            name = "AUTHORS.txt";
            text = "";
            fg = hex.pine;
          }
          {
            name = "brewfile";
            text = "";
            fg = hex.love;
          }
          {
            name = "bspwmrc";
            text = "";
            fg = hex.base;
          }
          {
            name = "build";
            text = "";
            fg = hex.gold;
          }
          {
            name = "build.gradle";
            text = "";
            fg = hex.pine;
          }
          {
            name = "build.zig.zon";
            text = "";
            fg = hex.gold;
          }
          {
            name = "bun.lockb";
            text = "";
            fg = hex.text;
          }
          {
            name = "cantorrc";
            text = "";
            fg = hex.pine;
          }
          {
            name = "checkhealth";
            text = "󰓙";
            fg = hex.pine;
          }
          {
            name = "cmakelists.txt";
            text = "";
            fg = hex.text;
          }
          {
            name = "code_of_conduct";
            text = "";
            fg = hex.love;
          }
          {
            name = "code_of_conduct.md";
            text = "";
            fg = hex.love;
          }
          {
            name = "commit_editmsg";
            text = "";
            fg = hex.love;
          }
          {
            name = "commitlint.config.js";
            text = "󰜘";
            fg = hex.pine;
          }
          {
            name = "commitlint.config.ts";
            text = "󰜘";
            fg = hex.pine;
          }
          {
            name = "compose.yaml";
            text = "󰡨";
            fg = hex.pine;
          }
          {
            name = "compose.yml";
            text = "󰡨";
            fg = hex.pine;
          }
          {
            name = "config";
            text = "";
            fg = hex.text;
          }
          {
            name = "containerfile";
            text = "󰡨";
            fg = hex.pine;
          }
          {
            name = "copying";
            text = "";
            fg = hex.gold;
          }
          {
            name = "copying.lesser";
            text = "";
            fg = hex.gold;
          }
          {
            name = "Directory.Build.props";
            text = "";
            fg = hex.pine;
          }
          {
            name = "Directory.Build.targets";
            text = "";
            fg = hex.pine;
          }
          {
            name = "Directory.Packages.props";
            text = "";
            fg = hex.pine;
          }
          {
            name = "docker-compose.yaml";
            text = "󰡨";
            fg = hex.pine;
          }
          {
            name = "docker-compose.yml";
            text = "󰡨";
            fg = hex.pine;
          }
          {
            name = "dockerfile";
            text = "󰡨";
            fg = hex.pine;
          }
          {
            name = "eslint.config.cjs";
            text = "";
            fg = hex.pine;
          }
          {
            name = "eslint.config.js";
            text = "";
            fg = hex.pine;
          }
          {
            name = "eslint.config.mjs";
            text = "";
            fg = hex.pine;
          }
          {
            name = "eslint.config.ts";
            text = "";
            fg = hex.pine;
          }
          {
            name = "ext_typoscript_setup.txt";
            text = "";
            fg = hex.gold;
          }
          {
            name = "favicon.ico";
            text = "";
            fg = hex.gold;
          }
          {
            name = "fp-info-cache";
            text = "";
            fg = hex.text;
          }
          {
            name = "fp-lib-table";
            text = "";
            fg = hex.text;
          }
          {
            name = "FreeCAD.conf";
            text = "";
            fg = hex.love;
          }
          {
            name = "Gemfile";
            text = "";
            fg = hex.love;
          }
          {
            name = "gnumakefile";
            text = "";
            fg = hex.text;
          }
          {
            name = "go.mod";
            text = "";
            fg = hex.pine;
          }
          {
            name = "go.sum";
            text = "";
            fg = hex.pine;
          }
          {
            name = "go.work";
            text = "";
            fg = hex.pine;
          }
          {
            name = "gradle-wrapper.properties";
            text = "";
            fg = hex.pine;
          }
          {
            name = "gradle.properties";
            text = "";
            fg = hex.pine;
          }
          {
            name = "gradlew";
            text = "";
            fg = hex.pine;
          }
          {
            name = "groovy";
            text = "";
            fg = hex.muted;
          }
          {
            name = "gruntfile.babel.js";
            text = "";
            fg = hex.gold;
          }
          {
            name = "gruntfile.coffee";
            text = "";
            fg = hex.gold;
          }
          {
            name = "gruntfile.js";
            text = "";
            fg = hex.gold;
          }
          {
            name = "gruntfile.ts";
            text = "";
            fg = hex.gold;
          }
          {
            name = "gtkrc";
            text = "";
            fg = hex.text;
          }
          {
            name = "gulpfile.babel.js";
            text = "";
            fg = hex.love;
          }
          {
            name = "gulpfile.coffee";
            text = "";
            fg = hex.love;
          }
          {
            name = "gulpfile.js";
            text = "";
            fg = hex.love;
          }
          {
            name = "gulpfile.ts";
            text = "";
            fg = hex.love;
          }
          {
            name = "hypridle.conf";
            text = "";
            fg = hex.pine;
          }
          {
            name = "hyprland.conf";
            text = "";
            fg = hex.pine;
          }
          {
            name = "hyprlock.conf";
            text = "";
            fg = hex.pine;
          }
          {
            name = "hyprpaper.conf";
            text = "";
            fg = hex.pine;
          }
          {
            name = "i18n.config.js";
            text = "󰗊";
            fg = hex.pine;
          }
          {
            name = "i18n.config.ts";
            text = "󰗊";
            fg = hex.pine;
          }
          {
            name = "i3blocks.conf";
            text = "";
            fg = hex.text;
          }
          {
            name = "i3status.conf";
            text = "";
            fg = hex.text;
          }
          {
            name = "index.theme";
            text = "";
            fg = hex.gold;
          }
          {
            name = "ionic.config.json";
            text = "";
            fg = hex.pine;
          }
          {
            name = "justfile";
            text = "";
            fg = hex.text;
          }
          {
            name = "kalgebrarc";
            text = "";
            fg = hex.pine;
          }
          {
            name = "kdeglobals";
            text = "";
            fg = hex.pine;
          }
          {
            name = "kdenlive-layoutsrc";
            text = "";
            fg = hex.pine;
          }
          {
            name = "kdenliverc";
            text = "";
            fg = hex.pine;
          }
          {
            name = "kritadisplayrc";
            text = "";
            fg = hex.pine;
          }
          {
            name = "kritarc";
            text = "";
            fg = hex.pine;
          }
          {
            name = "license";
            text = "";
            fg = hex.gold;
          }
          {
            name = "license.md";
            text = "";
            fg = hex.gold;
          }
          {
            name = "lxde-rc.xml";
            text = "";
            fg = hex.text;
          }
          {
            name = "lxqt.conf";
            text = "";
            fg = hex.pine;
          }
          {
            name = "makefile";
            text = "";
            fg = hex.text;
          }
          {
            name = "mix.lock";
            text = "";
            fg = hex.iris;
          }
          {
            name = "mpv.conf";
            text = "";
            fg = hex.overlay;
          }
          {
            name = "node_modules";
            text = "";
            fg = hex.love;
          }
          {
            name = "nuxt.config.cjs";
            text = "󱄆";
            fg = hex.gold;
          }
          {
            name = "nuxt.config.js";
            text = "󱄆";
            fg = hex.gold;
          }
          {
            name = "nuxt.config.mjs";
            text = "󱄆";
            fg = hex.gold;
          }
          {
            name = "nuxt.config.ts";
            text = "󱄆";
            fg = hex.gold;
          }
          {
            name = "package-lock.json";
            text = "";
            fg = hex.love;
          }
          {
            name = "package.json";
            text = "";
            fg = hex.love;
          }
          {
            name = "PKGBUILD";
            text = "";
            fg = hex.pine;
          }
          {
            name = "platformio.ini";
            text = "";
            fg = hex.gold;
          }
          {
            name = "pom.xml";
            text = "";
            fg = hex.love;
          }
          {
            name = "prettier.config.cjs";
            text = "";
            fg = hex.pine;
          }
          {
            name = "prettier.config.js";
            text = "";
            fg = hex.pine;
          }
          {
            name = "prettier.config.mjs";
            text = "";
            fg = hex.pine;
          }
          {
            name = "prettier.config.ts";
            text = "";
            fg = hex.pine;
          }
          {
            name = "procfile";
            text = "";
            fg = hex.iris;
          }
          {
            name = "PrusaSlicer.ini";
            text = "";
            fg = hex.gold;
          }
          {
            name = "PrusaSlicerGcodeViewer.ini";
            text = "";
            fg = hex.gold;
          }
          {
            name = "py.typed";
            text = "";
            fg = hex.gold;
          }
          {
            name = "QtProject.conf";
            text = "";
            fg = hex.gold;
          }
          {
            name = "rakefile";
            text = "";
            fg = hex.love;
          }
          {
            name = "readme";
            text = "󰂺";
            fg = hex.text;
          }
          {
            name = "readme.md";
            text = "󰂺";
            fg = hex.text;
          }
          {
            name = "rmd";
            text = "";
            fg = hex.pine;
          }
          {
            name = "robots.txt";
            text = "󰚩";
            fg = hex.muted;
          }
          {
            name = "security";
            text = "󰒃";
            fg = hex.text;
          }
          {
            name = "security.md";
            text = "󰒃";
            fg = hex.text;
          }
          {
            name = "settings.gradle";
            text = "";
            fg = hex.pine;
          }
          {
            name = "svelte.config.js";
            text = "";
            fg = hex.love;
          }
          {
            name = "sxhkdrc";
            text = "";
            fg = hex.base;
          }
          {
            name = "sym-lib-table";
            text = "";
            fg = hex.text;
          }
          {
            name = "tailwind.config.js";
            text = "󱏿";
            fg = hex.pine;
          }
          {
            name = "tailwind.config.mjs";
            text = "󱏿";
            fg = hex.pine;
          }
          {
            name = "tailwind.config.ts";
            text = "󱏿";
            fg = hex.pine;
          }
          {
            name = "tmux.conf";
            text = "";
            fg = hex.gold;
          }
          {
            name = "tmux.conf.local";
            text = "";
            fg = hex.gold;
          }
          {
            name = "tsconfig.json";
            text = "";
            fg = hex.pine;
          }
          {
            name = "unlicense";
            text = "";
            fg = hex.gold;
          }
          {
            name = "vagrantfile";
            text = "";
            fg = hex.pine;
          }
          {
            name = "vercel.json";
            text = "";
            fg = hex.text;
          }
          {
            name = "vlcrc";
            text = "󰕼";
            fg = hex.gold;
          }
          {
            name = "webpack";
            text = "󰜫";
            fg = hex.pine;
          }
          {
            name = "weston.ini";
            text = "";
            fg = hex.gold;
          }
          {
            name = "workspace";
            text = "";
            fg = hex.gold;
          }
          {
            name = "xmobarrc";
            text = "";
            fg = hex.love;
          }
          {
            name = "xmobarrc.hs";
            text = "";
            fg = hex.love;
          }
          {
            name = "xmonad.hs";
            text = "";
            fg = hex.love;
          }
          {
            name = "xorg.conf";
            text = "";
            fg = hex.love;
          }
          {
            name = "xsettingsd.conf";
            text = "";
            fg = hex.love;
          }
        ];
        exts = [
          {
            name = "3gp";
            text = "";
            fg = hex.gold;
          }
          {
            name = "3mf";
            text = "󰆧";
            fg = hex.text;
          }
          {
            name = "7z";
            text = "";
            fg = hex.gold;
          }
          {
            name = "a";
            text = "";
            fg = hex.text;
          }
          {
            name = "aac";
            text = "";
            fg = hex.pine;
          }
          {
            name = "adb";
            text = "";
            fg = hex.pine;
          }
          {
            name = "ads";
            text = "";
            fg = hex.text;
          }
          {
            name = "ai";
            text = "";
            fg = hex.gold;
          }
          {
            name = "aif";
            text = "";
            fg = hex.pine;
          }
          {
            name = "aiff";
            text = "";
            fg = hex.pine;
          }
          {
            name = "android";
            text = "";
            fg = hex.gold;
          }
          {
            name = "ape";
            text = "";
            fg = hex.pine;
          }
          {
            name = "apk";
            text = "";
            fg = hex.gold;
          }
          {
            name = "apl";
            text = "";
            fg = hex.gold;
          }
          {
            name = "app";
            text = "";
            fg = hex.love;
          }
          {
            name = "applescript";
            text = "";
            fg = hex.text;
          }
          {
            name = "asc";
            text = "󰦝";
            fg = hex.muted;
          }
          {
            name = "asm";
            text = "";
            fg = hex.pine;
          }
          {
            name = "ass";
            text = "󰨖";
            fg = hex.gold;
          }
          {
            name = "astro";
            text = "";
            fg = hex.love;
          }
          {
            name = "avif";
            text = "";
            fg = hex.iris;
          }
          {
            name = "awk";
            text = "";
            fg = hex.base;
          }
          {
            name = "azcli";
            text = "";
            fg = hex.pine;
          }
          {
            name = "bak";
            text = "󰁯";
            fg = hex.text;
          }
          {
            name = "bash";
            text = "";
            fg = hex.gold;
          }
          {
            name = "bat";
            text = "";
            fg = hex.gold;
          }
          {
            name = "bazel";
            text = "";
            fg = hex.gold;
          }
          {
            name = "bib";
            text = "󱉟";
            fg = hex.gold;
          }
          {
            name = "bicep";
            text = "";
            fg = hex.pine;
          }
          {
            name = "bicepparam";
            text = "";
            fg = hex.iris;
          }
          {
            name = "bin";
            text = "";
            fg = hex.love;
          }
          {
            name = "blade.php";
            text = "";
            fg = hex.love;
          }
          {
            name = "blend";
            text = "󰂫";
            fg = hex.gold;
          }
          {
            name = "blp";
            text = "󰺾";
            fg = hex.pine;
          }
          {
            name = "bmp";
            text = "";
            fg = hex.iris;
          }
          {
            name = "bqn";
            text = "";
            fg = hex.gold;
          }
          {
            name = "brep";
            text = "󰻫";
            fg = hex.foam;
          }
          {
            name = "bz";
            text = "";
            fg = hex.gold;
          }
          {
            name = "bz2";
            text = "";
            fg = hex.gold;
          }
          {
            name = "bz3";
            text = "";
            fg = hex.gold;
          }
          {
            name = "bzl";
            text = "";
            fg = hex.gold;
          }
          {
            name = "c";
            text = "";
            fg = hex.pine;
          }
          {
            name = "c++";
            text = "";
            fg = hex.love;
          }
          {
            name = "cache";
            text = "";
            fg = hex.text;
          }
          {
            name = "cast";
            text = "";
            fg = hex.gold;
          }
          {
            name = "cbl";
            text = "";
            fg = hex.pine;
          }
          {
            name = "cc";
            text = "";
            fg = hex.love;
          }
          {
            name = "ccm";
            text = "";
            fg = hex.love;
          }
          {
            name = "cfg";
            text = "";
            fg = hex.text;
          }
          {
            name = "cjs";
            text = "";
            fg = hex.gold;
          }
          {
            name = "clj";
            text = "";
            fg = hex.gold;
          }
          {
            name = "cljc";
            text = "";
            fg = hex.gold;
          }
          {
            name = "cljd";
            text = "";
            fg = hex.pine;
          }
          {
            name = "cljs";
            text = "";
            fg = hex.pine;
          }
          {
            name = "cmake";
            text = "";
            fg = hex.text;
          }
          {
            name = "cob";
            text = "";
            fg = hex.pine;
          }
          {
            name = "cobol";
            text = "";
            fg = hex.pine;
          }
          {
            name = "coffee";
            text = "";
            fg = hex.gold;
          }
          {
            name = "conda";
            text = "";
            fg = hex.gold;
          }
          {
            name = "conf";
            text = "";
            fg = hex.text;
          }
          {
            name = "config.ru";
            text = "";
            fg = hex.love;
          }
          {
            name = "cow";
            text = "󰆚";
            fg = hex.gold;
          }
          {
            name = "cp";
            text = "";
            fg = hex.pine;
          }
          {
            name = "cpp";
            text = "";
            fg = hex.pine;
          }
          {
            name = "cppm";
            text = "";
            fg = hex.pine;
          }
          {
            name = "cpy";
            text = "";
            fg = hex.pine;
          }
          {
            name = "cr";
            text = "";
            fg = hex.text;
          }
          {
            name = "crdownload";
            text = "";
            fg = hex.pine;
          }
          {
            name = "cs";
            text = "󰌛";
            fg = hex.gold;
          }
          {
            name = "csh";
            text = "";
            fg = hex.base;
          }
          {
            name = "cshtml";
            text = "󱦗";
            fg = hex.pine;
          }
          {
            name = "cson";
            text = "";
            fg = hex.gold;
          }
          {
            name = "csproj";
            text = "󰪮";
            fg = hex.pine;
          }
          {
            name = "css";
            text = "";
            fg = hex.pine;
          }
          {
            name = "csv";
            text = "";
            fg = hex.gold;
          }
          {
            name = "cts";
            text = "";
            fg = hex.pine;
          }
          {
            name = "cu";
            text = "";
            fg = hex.gold;
          }
          {
            name = "cue";
            text = "󰲹";
            fg = hex.rose;
          }
          {
            name = "cuh";
            text = "";
            fg = hex.iris;
          }
          {
            name = "cxx";
            text = "";
            fg = hex.pine;
          }
          {
            name = "cxxm";
            text = "";
            fg = hex.pine;
          }
          {
            name = "d";
            text = "";
            fg = hex.love;
          }
          {
            name = "d.ts";
            text = "";
            fg = hex.gold;
          }
          {
            name = "dart";
            text = "";
            fg = hex.pine;
          }
          {
            name = "db";
            text = "";
            fg = hex.text;
          }
          {
            name = "dconf";
            text = "";
            fg = hex.text;
          }
          {
            name = "desktop";
            text = "";
            fg = hex.iris;
          }
          {
            name = "diff";
            text = "";
            fg = hex.base;
          }
          {
            name = "dll";
            text = "";
            fg = hex.rose;
          }
          {
            name = "doc";
            text = "󰈬";
            fg = hex.pine;
          }
          {
            name = "Dockerfile";
            text = "󰡨";
            fg = hex.pine;
          }
          {
            name = "docx";
            text = "󰈬";
            fg = hex.pine;
          }
          {
            name = "dot";
            text = "󱁉";
            fg = hex.pine;
          }
          {
            name = "download";
            text = "";
            fg = hex.pine;
          }
          {
            name = "drl";
            text = "";
            fg = hex.rose;
          }
          {
            name = "dropbox";
            text = "";
            fg = hex.pine;
          }
          {
            name = "dump";
            text = "";
            fg = hex.text;
          }
          {
            name = "dwg";
            text = "󰻫";
            fg = hex.foam;
          }
          {
            name = "dxf";
            text = "󰻫";
            fg = hex.foam;
          }
          {
            name = "ebook";
            text = "";
            fg = hex.gold;
          }
          {
            name = "ebuild";
            text = "";
            fg = hex.overlay;
          }
          {
            name = "edn";
            text = "";
            fg = hex.pine;
          }
          {
            name = "eex";
            text = "";
            fg = hex.iris;
          }
          {
            name = "ejs";
            text = "";
            fg = hex.gold;
          }
          {
            name = "el";
            text = "";
            fg = hex.iris;
          }
          {
            name = "elc";
            text = "";
            fg = hex.iris;
          }
          {
            name = "elf";
            text = "";
            fg = hex.love;
          }
          {
            name = "elm";
            text = "";
            fg = hex.pine;
          }
          {
            name = "eln";
            text = "";
            fg = hex.iris;
          }
          {
            name = "env";
            text = "";
            fg = hex.gold;
          }
          {
            name = "eot";
            text = "";
            fg = hex.text;
          }
          {
            name = "epp";
            text = "";
            fg = hex.gold;
          }
          {
            name = "epub";
            text = "";
            fg = hex.gold;
          }
          {
            name = "erb";
            text = "";
            fg = hex.love;
          }
          {
            name = "erl";
            text = "";
            fg = hex.love;
          }
          {
            name = "ex";
            text = "";
            fg = hex.iris;
          }
          {
            name = "exe";
            text = "";
            fg = hex.love;
          }
          {
            name = "exs";
            text = "";
            fg = hex.iris;
          }
          {
            name = "f#";
            text = "";
            fg = hex.pine;
          }
          {
            name = "f3d";
            text = "󰻫";
            fg = hex.foam;
          }
          {
            name = "f90";
            text = "󱈚";
            fg = hex.iris;
          }
          {
            name = "fbx";
            text = "󰆧";
            fg = hex.text;
          }
          {
            name = "fcbak";
            text = "";
            fg = hex.love;
          }
          {
            name = "fcmacro";
            text = "";
            fg = hex.love;
          }
          {
            name = "fcmat";
            text = "";
            fg = hex.love;
          }
          {
            name = "fcparam";
            text = "";
            fg = hex.love;
          }
          {
            name = "fcscript";
            text = "";
            fg = hex.love;
          }
          {
            name = "fcstd";
            text = "";
            fg = hex.love;
          }
          {
            name = "fcstd1";
            text = "";
            fg = hex.love;
          }
          {
            name = "fctb";
            text = "";
            fg = hex.love;
          }
          {
            name = "fctl";
            text = "";
            fg = hex.love;
          }
          {
            name = "fdmdownload";
            text = "";
            fg = hex.pine;
          }
          {
            name = "feature";
            text = "";
            fg = hex.gold;
          }
          {
            name = "fish";
            text = "";
            fg = hex.base;
          }
          {
            name = "flac";
            text = "";
            fg = hex.pine;
          }
          {
            name = "flc";
            text = "";
            fg = hex.text;
          }
          {
            name = "flf";
            text = "";
            fg = hex.text;
          }
          {
            name = "fnl";
            text = "";
            fg = hex.text;
          }
          {
            name = "fodg";
            text = "";
            fg = hex.gold;
          }
          {
            name = "fodp";
            text = "";
            fg = hex.gold;
          }
          {
            name = "fods";
            text = "";
            fg = hex.gold;
          }
          {
            name = "fodt";
            text = "";
            fg = hex.pine;
          }
          {
            name = "fs";
            text = "";
            fg = hex.pine;
          }
          {
            name = "fsi";
            text = "";
            fg = hex.pine;
          }
          {
            name = "fsscript";
            text = "";
            fg = hex.pine;
          }
          {
            name = "fsx";
            text = "";
            fg = hex.pine;
          }
          {
            name = "gcode";
            text = "󰐫";
            fg = hex.pine;
          }
          {
            name = "gd";
            text = "";
            fg = hex.text;
          }
          {
            name = "gemspec";
            text = "";
            fg = hex.love;
          }
          {
            name = "gif";
            text = "";
            fg = hex.iris;
          }
          {
            name = "git";
            text = "";
            fg = hex.love;
          }
          {
            name = "glb";
            text = "";
            fg = hex.gold;
          }
          {
            name = "gleam";
            text = "";
            fg = hex.iris;
          }
          {
            name = "gnumakefile";
            text = "";
            fg = hex.text;
          }
          {
            name = "go";
            text = "";
            fg = hex.pine;
          }
          {
            name = "godot";
            text = "";
            fg = hex.text;
          }
          {
            name = "gpr";
            text = "";
            fg = hex.pine;
          }
          {
            name = "gql";
            text = "";
            fg = hex.love;
          }
          {
            name = "gradle";
            text = "";
            fg = hex.pine;
          }
          {
            name = "graphql";
            text = "";
            fg = hex.love;
          }
          {
            name = "gresource";
            text = "";
            fg = hex.text;
          }
          {
            name = "gv";
            text = "󱁉";
            fg = hex.pine;
          }
          {
            name = "gz";
            text = "";
            fg = hex.gold;
          }
          {
            name = "h";
            text = "";
            fg = hex.iris;
          }
          {
            name = "haml";
            text = "";
            fg = hex.text;
          }
          {
            name = "hbs";
            text = "";
            fg = hex.gold;
          }
          {
            name = "heex";
            text = "";
            fg = hex.iris;
          }
          {
            name = "hex";
            text = "";
            fg = hex.pine;
          }
          {
            name = "hh";
            text = "";
            fg = hex.iris;
          }
          {
            name = "hpp";
            text = "";
            fg = hex.iris;
          }
          {
            name = "hrl";
            text = "";
            fg = hex.love;
          }
          {
            name = "hs";
            text = "";
            fg = hex.iris;
          }
          {
            name = "htm";
            text = "";
            fg = hex.love;
          }
          {
            name = "html";
            text = "";
            fg = hex.love;
          }
          {
            name = "http";
            text = "";
            fg = hex.pine;
          }
          {
            name = "huff";
            text = "󰡘";
            fg = hex.pine;
          }
          {
            name = "hurl";
            text = "";
            fg = hex.love;
          }
          {
            name = "hx";
            text = "";
            fg = hex.gold;
          }
          {
            name = "hxx";
            text = "";
            fg = hex.iris;
          }
          {
            name = "ical";
            text = "";
            fg = hex.pine;
          }
          {
            name = "icalendar";
            text = "";
            fg = hex.pine;
          }
          {
            name = "ico";
            text = "";
            fg = hex.gold;
          }
          {
            name = "ics";
            text = "";
            fg = hex.pine;
          }
          {
            name = "ifb";
            text = "";
            fg = hex.pine;
          }
          {
            name = "ifc";
            text = "󰻫";
            fg = hex.foam;
          }
          {
            name = "ige";
            text = "󰻫";
            fg = hex.foam;
          }
          {
            name = "iges";
            text = "󰻫";
            fg = hex.foam;
          }
          {
            name = "igs";
            text = "󰻫";
            fg = hex.foam;
          }
          {
            name = "image";
            text = "";
            fg = hex.text;
          }
          {
            name = "img";
            text = "";
            fg = hex.text;
          }
          {
            name = "import";
            text = "";
            fg = hex.text;
          }
          {
            name = "info";
            text = "";
            fg = hex.foam;
          }
          {
            name = "ini";
            text = "";
            fg = hex.text;
          }
          {
            name = "ino";
            text = "";
            fg = hex.pine;
          }
          {
            name = "ipynb";
            text = "";
            fg = hex.gold;
          }
          {
            name = "iso";
            text = "";
            fg = hex.text;
          }
          {
            name = "ixx";
            text = "";
            fg = hex.pine;
          }
          {
            name = "java";
            text = "";
            fg = hex.love;
          }
          {
            name = "jl";
            text = "";
            fg = hex.iris;
          }
          {
            name = "jpeg";
            text = "";
            fg = hex.iris;
          }
          {
            name = "jpg";
            text = "";
            fg = hex.iris;
          }
          {
            name = "js";
            text = "";
            fg = hex.gold;
          }
          {
            name = "json";
            text = "";
            fg = hex.gold;
          }
          {
            name = "json5";
            text = "";
            fg = hex.gold;
          }
          {
            name = "jsonc";
            text = "";
            fg = hex.gold;
          }
          {
            name = "jsx";
            text = "";
            fg = hex.pine;
          }
          {
            name = "jwmrc";
            text = "";
            fg = hex.pine;
          }
          {
            name = "jxl";
            text = "";
            fg = hex.iris;
          }
          {
            name = "kbx";
            text = "󰯄";
            fg = hex.text;
          }
          {
            name = "kdb";
            text = "";
            fg = hex.gold;
          }
          {
            name = "kdbx";
            text = "";
            fg = hex.gold;
          }
          {
            name = "kdenlive";
            text = "";
            fg = hex.pine;
          }
          {
            name = "kdenlivetitle";
            text = "";
            fg = hex.pine;
          }
          {
            name = "kicad_dru";
            text = "";
            fg = hex.text;
          }
          {
            name = "kicad_mod";
            text = "";
            fg = hex.text;
          }
          {
            name = "kicad_pcb";
            text = "";
            fg = hex.text;
          }
          {
            name = "kicad_prl";
            text = "";
            fg = hex.text;
          }
          {
            name = "kicad_pro";
            text = "";
            fg = hex.text;
          }
          {
            name = "kicad_sch";
            text = "";
            fg = hex.text;
          }
          {
            name = "kicad_sym";
            text = "";
            fg = hex.text;
          }
          {
            name = "kicad_wks";
            text = "";
            fg = hex.text;
          }
          {
            name = "ko";
            text = "";
            fg = hex.text;
          }
          {
            name = "kpp";
            text = "";
            fg = hex.pine;
          }
          {
            name = "kra";
            text = "";
            fg = hex.pine;
          }
          {
            name = "krz";
            text = "";
            fg = hex.pine;
          }
          {
            name = "ksh";
            text = "";
            fg = hex.text;
          }
          {
            name = "kt";
            text = "";
            fg = hex.pine;
          }
          {
            name = "kts";
            text = "";
            fg = hex.pine;
          }
          {
            name = "lck";
            text = "";
            fg = hex.text;
          }
          {
            name = "leex";
            text = "";
            fg = hex.iris;
          }
          {
            name = "less";
            text = "";
            fg = hex.iris;
          }
          {
            name = "lff";
            text = "";
            fg = hex.text;
          }
          {
            name = "lhs";
            text = "";
            fg = hex.iris;
          }
          {
            name = "lib";
            text = "";
            fg = hex.rose;
          }
          {
            name = "license";
            text = "";
            fg = hex.gold;
          }
          {
            name = "liquid";
            text = "";
            fg = hex.gold;
          }
          {
            name = "lock";
            text = "";
            fg = hex.text;
          }
          {
            name = "log";
            text = "󰌱";
            fg = hex.text;
          }
          {
            name = "lrc";
            text = "󰨖";
            fg = hex.gold;
          }
          {
            name = "lua";
            text = "";
            fg = hex.pine;
          }
          {
            name = "luac";
            text = "";
            fg = hex.pine;
          }
          {
            name = "luau";
            text = "";
            fg = hex.pine;
          }
          {
            name = "m";
            text = "";
            fg = hex.pine;
          }
          {
            name = "m3u";
            text = "󰲹";
            fg = hex.rose;
          }
          {
            name = "m3u8";
            text = "󰲹";
            fg = hex.rose;
          }
          {
            name = "m4a";
            text = "";
            fg = hex.pine;
          }
          {
            name = "m4v";
            text = "";
            fg = hex.gold;
          }
          {
            name = "magnet";
            text = "";
            fg = hex.love;
          }
          {
            name = "makefile";
            text = "";
            fg = hex.text;
          }
          {
            name = "markdown";
            text = "";
            fg = hex.text;
          }
          {
            name = "material";
            text = "";
            fg = hex.love;
          }
          {
            name = "md";
            text = "";
            fg = hex.text;
          }
          {
            name = "md5";
            text = "󰕥";
            fg = hex.subtle;
          }
          {
            name = "mdx";
            text = "";
            fg = hex.pine;
          }
          {
            name = "mint";
            text = "󰌪";
            fg = hex.pine;
          }
          {
            name = "mjs";
            text = "";
            fg = hex.gold;
          }
          {
            name = "mk";
            text = "";
            fg = hex.text;
          }
          {
            name = "mkv";
            text = "";
            fg = hex.gold;
          }
          {
            name = "ml";
            text = "";
            fg = hex.gold;
          }
          {
            name = "mli";
            text = "";
            fg = hex.gold;
          }
          {
            name = "mm";
            text = "";
            fg = hex.pine;
          }
          {
            name = "mo";
            text = "";
            fg = hex.pine;
          }
          {
            name = "mobi";
            text = "";
            fg = hex.gold;
          }
          {
            name = "mojo";
            text = "";
            fg = hex.love;
          }
          {
            name = "mov";
            text = "";
            fg = hex.gold;
          }
          {
            name = "mp3";
            text = "";
            fg = hex.pine;
          }
          {
            name = "mp4";
            text = "";
            fg = hex.gold;
          }
          {
            name = "mpp";
            text = "";
            fg = hex.pine;
          }
          {
            name = "msf";
            text = "";
            fg = hex.pine;
          }
          {
            name = "mts";
            text = "";
            fg = hex.pine;
          }
          {
            name = "mustache";
            text = "";
            fg = hex.gold;
          }
          {
            name = "nfo";
            text = "";
            fg = hex.foam;
          }
          {
            name = "nim";
            text = "";
            fg = hex.gold;
          }
          {
            name = "nix";
            text = "";
            fg = hex.pine;
          }
          {
            name = "norg";
            text = "";
            fg = hex.pine;
          }
          {
            name = "nswag";
            text = "";
            fg = hex.gold;
          }
          {
            name = "nu";
            text = "";
            fg = hex.gold;
          }
          {
            name = "o";
            text = "";
            fg = hex.love;
          }
          {
            name = "obj";
            text = "󰆧";
            fg = hex.text;
          }
          {
            name = "odf";
            text = "";
            fg = hex.love;
          }
          {
            name = "odg";
            text = "";
            fg = hex.gold;
          }
          {
            name = "odin";
            text = "󰟢";
            fg = hex.pine;
          }
          {
            name = "odp";
            text = "";
            fg = hex.gold;
          }
          {
            name = "ods";
            text = "";
            fg = hex.gold;
          }
          {
            name = "odt";
            text = "";
            fg = hex.pine;
          }
          {
            name = "oga";
            text = "";
            fg = hex.pine;
          }
          {
            name = "ogg";
            text = "";
            fg = hex.pine;
          }
          {
            name = "ogv";
            text = "";
            fg = hex.gold;
          }
          {
            name = "ogx";
            text = "";
            fg = hex.gold;
          }
          {
            name = "opus";
            text = "";
            fg = hex.pine;
          }
          {
            name = "org";
            text = "";
            fg = hex.foam;
          }
          {
            name = "otf";
            text = "";
            fg = hex.text;
          }
          {
            name = "out";
            text = "";
            fg = hex.love;
          }
          {
            name = "part";
            text = "";
            fg = hex.pine;
          }
          {
            name = "patch";
            text = "";
            fg = hex.base;
          }
          {
            name = "pck";
            text = "";
            fg = hex.text;
          }
          {
            name = "pcm";
            text = "";
            fg = hex.pine;
          }
          {
            name = "pdf";
            text = "";
            fg = hex.love;
          }
          {
            name = "php";
            text = "";
            fg = hex.iris;
          }
          {
            name = "pl";
            text = "";
            fg = hex.pine;
          }
          {
            name = "pls";
            text = "󰲹";
            fg = hex.rose;
          }
          {
            name = "ply";
            text = "󰆧";
            fg = hex.text;
          }
          {
            name = "pm";
            text = "";
            fg = hex.pine;
          }
          {
            name = "png";
            text = "";
            fg = hex.iris;
          }
          {
            name = "po";
            text = "";
            fg = hex.pine;
          }
          {
            name = "pot";
            text = "";
            fg = hex.pine;
          }
          {
            name = "pp";
            text = "";
            fg = hex.gold;
          }
          {
            name = "ppt";
            text = "󰈧";
            fg = hex.love;
          }
          {
            name = "pptx";
            text = "󰈧";
            fg = hex.love;
          }
          {
            name = "prisma";
            text = "";
            fg = hex.pine;
          }
          {
            name = "pro";
            text = "";
            fg = hex.gold;
          }
          {
            name = "ps1";
            text = "󰨊";
            fg = hex.pine;
          }
          {
            name = "psb";
            text = "";
            fg = hex.pine;
          }
          {
            name = "psd";
            text = "";
            fg = hex.pine;
          }
          {
            name = "psd1";
            text = "󰨊";
            fg = hex.pine;
          }
          {
            name = "psm1";
            text = "󰨊";
            fg = hex.pine;
          }
          {
            name = "pub";
            text = "󰷖";
            fg = hex.gold;
          }
          {
            name = "pxd";
            text = "";
            fg = hex.pine;
          }
          {
            name = "pxi";
            text = "";
            fg = hex.pine;
          }
          {
            name = "py";
            text = "";
            fg = hex.gold;
          }
          {
            name = "pyc";
            text = "";
            fg = hex.gold;
          }
          {
            name = "pyd";
            text = "";
            fg = hex.gold;
          }
          {
            name = "pyi";
            text = "";
            fg = hex.gold;
          }
          {
            name = "pyo";
            text = "";
            fg = hex.gold;
          }
          {
            name = "pyw";
            text = "";
            fg = hex.pine;
          }
          {
            name = "pyx";
            text = "";
            fg = hex.pine;
          }
          {
            name = "qm";
            text = "";
            fg = hex.pine;
          }
          {
            name = "qml";
            text = "";
            fg = hex.gold;
          }
          {
            name = "qrc";
            text = "";
            fg = hex.gold;
          }
          {
            name = "qss";
            text = "";
            fg = hex.gold;
          }
          {
            name = "query";
            text = "";
            fg = hex.gold;
          }
          {
            name = "r";
            text = "󰟔";
            fg = hex.pine;
          }
          {
            name = "R";
            text = "󰟔";
            fg = hex.pine;
          }
          {
            name = "rake";
            text = "";
            fg = hex.love;
          }
          {
            name = "rar";
            text = "";
            fg = hex.gold;
          }
          {
            name = "razor";
            text = "󱦘";
            fg = hex.pine;
          }
          {
            name = "rb";
            text = "";
            fg = hex.love;
          }
          {
            name = "res";
            text = "";
            fg = hex.love;
          }
          {
            name = "resi";
            text = "";
            fg = hex.love;
          }
          {
            name = "rlib";
            text = "";
            fg = hex.rose;
          }
          {
            name = "rmd";
            text = "";
            fg = hex.pine;
          }
          {
            name = "rproj";
            text = "󰗆";
            fg = hex.gold;
          }
          {
            name = "rs";
            text = "";
            fg = hex.rose;
          }
          {
            name = "rss";
            text = "";
            fg = hex.gold;
          }
          {
            name = "s";
            text = "";
            fg = hex.pine;
          }
          {
            name = "sass";
            text = "";
            fg = hex.love;
          }
          {
            name = "sbt";
            text = "";
            fg = hex.love;
          }
          {
            name = "sc";
            text = "";
            fg = hex.love;
          }
          {
            name = "scad";
            text = "";
            fg = hex.gold;
          }
          {
            name = "scala";
            text = "";
            fg = hex.love;
          }
          {
            name = "scm";
            text = "󰘧";
            fg = hex.text;
          }
          {
            name = "scss";
            text = "";
            fg = hex.love;
          }
          {
            name = "sh";
            text = "";
            fg = hex.text;
          }
          {
            name = "sha1";
            text = "󰕥";
            fg = hex.subtle;
          }
          {
            name = "sha224";
            text = "󰕥";
            fg = hex.subtle;
          }
          {
            name = "sha256";
            text = "󰕥";
            fg = hex.subtle;
          }
          {
            name = "sha384";
            text = "󰕥";
            fg = hex.subtle;
          }
          {
            name = "sha512";
            text = "󰕥";
            fg = hex.subtle;
          }
          {
            name = "sig";
            text = "󰘧";
            fg = hex.gold;
          }
          {
            name = "signature";
            text = "󰘧";
            fg = hex.gold;
          }
          {
            name = "skp";
            text = "󰻫";
            fg = hex.foam;
          }
          {
            name = "sldasm";
            text = "󰻫";
            fg = hex.foam;
          }
          {
            name = "sldprt";
            text = "󰻫";
            fg = hex.foam;
          }
          {
            name = "slim";
            text = "";
            fg = hex.love;
          }
          {
            name = "sln";
            text = "";
            fg = hex.pine;
          }
          {
            name = "slnx";
            text = "";
            fg = hex.pine;
          }
          {
            name = "slvs";
            text = "󰻫";
            fg = hex.foam;
          }
          {
            name = "sml";
            text = "󰘧";
            fg = hex.gold;
          }
          {
            name = "so";
            text = "";
            fg = hex.text;
          }
          {
            name = "sol";
            text = "";
            fg = hex.pine;
          }
          {
            name = "spec.js";
            text = "";
            fg = hex.gold;
          }
          {
            name = "spec.jsx";
            text = "";
            fg = hex.pine;
          }
          {
            name = "spec.ts";
            text = "";
            fg = hex.pine;
          }
          {
            name = "spec.tsx";
            text = "";
            fg = hex.pine;
          }
          {
            name = "spx";
            text = "";
            fg = hex.pine;
          }
          {
            name = "sql";
            text = "";
            fg = hex.text;
          }
          {
            name = "sqlite";
            text = "";
            fg = hex.text;
          }
          {
            name = "sqlite3";
            text = "";
            fg = hex.text;
          }
          {
            name = "srt";
            text = "󰨖";
            fg = hex.gold;
          }
          {
            name = "ssa";
            text = "󰨖";
            fg = hex.gold;
          }
          {
            name = "ste";
            text = "󰻫";
            fg = hex.foam;
          }
          {
            name = "step";
            text = "󰻫";
            fg = hex.foam;
          }
          {
            name = "stl";
            text = "󰆧";
            fg = hex.text;
          }
          {
            name = "stp";
            text = "󰻫";
            fg = hex.foam;
          }
          {
            name = "strings";
            text = "";
            fg = hex.pine;
          }
          {
            name = "styl";
            text = "";
            fg = hex.gold;
          }
          {
            name = "sub";
            text = "󰨖";
            fg = hex.gold;
          }
          {
            name = "sublime";
            text = "";
            fg = hex.gold;
          }
          {
            name = "suo";
            text = "";
            fg = hex.pine;
          }
          {
            name = "sv";
            text = "󰍛";
            fg = hex.gold;
          }
          {
            name = "svelte";
            text = "";
            fg = hex.love;
          }
          {
            name = "svg";
            text = "󰜡";
            fg = hex.gold;
          }
          {
            name = "svh";
            text = "󰍛";
            fg = hex.gold;
          }
          {
            name = "swift";
            text = "";
            fg = hex.gold;
          }
          {
            name = "t";
            text = "";
            fg = hex.pine;
          }
          {
            name = "tbc";
            text = "󰛓";
            fg = hex.pine;
          }
          {
            name = "tcl";
            text = "󰛓";
            fg = hex.pine;
          }
          {
            name = "templ";
            text = "";
            fg = hex.gold;
          }
          {
            name = "terminal";
            text = "";
            fg = hex.gold;
          }
          {
            name = "test.js";
            text = "";
            fg = hex.gold;
          }
          {
            name = "test.jsx";
            text = "";
            fg = hex.pine;
          }
          {
            name = "test.ts";
            text = "";
            fg = hex.pine;
          }
          {
            name = "test.tsx";
            text = "";
            fg = hex.pine;
          }
          {
            name = "tex";
            text = "";
            fg = hex.gold;
          }
          {
            name = "tf";
            text = "";
            fg = hex.pine;
          }
          {
            name = "tfvars";
            text = "";
            fg = hex.pine;
          }
          {
            name = "tgz";
            text = "";
            fg = hex.gold;
          }
          {
            name = "tmux";
            text = "";
            fg = hex.gold;
          }
          {
            name = "toml";
            text = "";
            fg = hex.love;
          }
          {
            name = "torrent";
            text = "";
            fg = hex.pine;
          }
          {
            name = "tres";
            text = "";
            fg = hex.text;
          }
          {
            name = "ts";
            text = "";
            fg = hex.pine;
          }
          {
            name = "tscn";
            text = "";
            fg = hex.text;
          }
          {
            name = "tsconfig";
            text = "";
            fg = hex.gold;
          }
          {
            name = "tsx";
            text = "";
            fg = hex.pine;
          }
          {
            name = "ttf";
            text = "";
            fg = hex.text;
          }
          {
            name = "twig";
            text = "";
            fg = hex.gold;
          }
          {
            name = "txt";
            text = "󰈙";
            fg = hex.gold;
          }
          {
            name = "txz";
            text = "";
            fg = hex.gold;
          }
          {
            name = "typ";
            text = "";
            fg = hex.pine;
          }
          {
            name = "typoscript";
            text = "";
            fg = hex.gold;
          }
          {
            name = "ui";
            text = "";
            fg = hex.pine;
          }
          {
            name = "v";
            text = "󰍛";
            fg = hex.gold;
          }
          {
            name = "vala";
            text = "";
            fg = hex.pine;
          }
          {
            name = "vh";
            text = "󰍛";
            fg = hex.gold;
          }
          {
            name = "vhd";
            text = "󰍛";
            fg = hex.gold;
          }
          {
            name = "vhdl";
            text = "󰍛";
            fg = hex.gold;
          }
          {
            name = "vi";
            text = "";
            fg = hex.gold;
          }
          {
            name = "vim";
            text = "";
            fg = hex.gold;
          }
          {
            name = "vsh";
            text = "";
            fg = hex.pine;
          }
          {
            name = "vsix";
            text = "";
            fg = hex.pine;
          }
          {
            name = "vue";
            text = "";
            fg = hex.gold;
          }
          {
            name = "wasm";
            text = "";
            fg = hex.pine;
          }
          {
            name = "wav";
            text = "";
            fg = hex.pine;
          }
          {
            name = "webm";
            text = "";
            fg = hex.gold;
          }
          {
            name = "webmanifest";
            text = "";
            fg = hex.gold;
          }
          {
            name = "webp";
            text = "";
            fg = hex.iris;
          }
          {
            name = "webpack";
            text = "󰜫";
            fg = hex.pine;
          }
          {
            name = "wma";
            text = "";
            fg = hex.pine;
          }
          {
            name = "woff";
            text = "";
            fg = hex.text;
          }
          {
            name = "woff2";
            text = "";
            fg = hex.text;
          }
          {
            name = "wrl";
            text = "󰆧";
            fg = hex.text;
          }
          {
            name = "wrz";
            text = "󰆧";
            fg = hex.text;
          }
          {
            name = "wv";
            text = "";
            fg = hex.pine;
          }
          {
            name = "wvc";
            text = "";
            fg = hex.pine;
          }
          {
            name = "x";
            text = "";
            fg = hex.pine;
          }
          {
            name = "xaml";
            text = "󰙳";
            fg = hex.pine;
          }
          {
            name = "xcf";
            text = "";
            fg = hex.base;
          }
          {
            name = "xcplayground";
            text = "";
            fg = hex.gold;
          }
          {
            name = "xcstrings";
            text = "";
            fg = hex.pine;
          }
          {
            name = "xls";
            text = "󰈛";
            fg = hex.pine;
          }
          {
            name = "xlsx";
            text = "󰈛";
            fg = hex.pine;
          }
          {
            name = "xm";
            text = "";
            fg = hex.pine;
          }
          {
            name = "xml";
            text = "󰗀";
            fg = hex.gold;
          }
          {
            name = "xpi";
            text = "";
            fg = hex.love;
          }
          {
            name = "xul";
            text = "";
            fg = hex.gold;
          }
          {
            name = "xz";
            text = "";
            fg = hex.gold;
          }
          {
            name = "yaml";
            text = "";
            fg = hex.text;
          }
          {
            name = "yml";
            text = "";
            fg = hex.text;
          }
          {
            name = "zig";
            text = "";
            fg = hex.gold;
          }
          {
            name = "zip";
            text = "";
            fg = hex.gold;
          }
          {
            name = "zsh";
            text = "";
            fg = hex.gold;
          }
          {
            name = "zst";
            text = "";
            fg = hex.gold;
          }
          {
            name = "🔥";
            text = "";
            fg = hex.love;
          }
        ];
      };
    };
  };
}
