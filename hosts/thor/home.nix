{ config, pkgs, ... }:
{
  imports = [
    ../../users/zmeyer/home.nix
    ../../profiles/home/dev.nix
    ../../profiles/home/docker.nix
    ../../profiles/desktop/hyprland/home.nix
  ];

  my = {
    ai = {
      aseprite-mcp = {
        enable = false;
        workspace = "${config.home.homeDirectory}/Development/repos/github.com/Waypoint-Interactive/0";
      };
      google.antigravity = {
        app.enable = true;
        cli.enable = true;
      };
      oai = {
        codex.enable = true;
        desktop.enable = true;
        dots.enable = false;
      };
      opencode.desktop.enable = true;
      pi.enable = true;
      xai = {
        grok-build.enable = true;
        bot.enable = false;
      };
    };

    browsers = {
      default = "helium";
      helium.enable = true;
      firefox.enable = true;
      ladybird.enable = true;
    };
    game-development.enable = false;
    jetbrains = {
      enable = true;
      datagrip.enable = true;
    };

    hyprland = {
      # 32:9: scrolling tape of 50% columns instead of dwindle halves.
      layout = "scrolling";
      monitors = [
        {
          output = "";
          mode = "5120x1440@239.76";
          position = "auto";
          scale = 1;
        }
      ];
      startup = [ "goxlr-daemon" ];
      # Chat/music apps, each spawned onto its own workspace.
      binds =
        map
          (app: {
            keys = "${config.my.hyprland.mod} + ${app.key}";
            inherit (app) exec;
            execRules.workspace = "${app.workspace} silent";
          })
          [
            {
              key = "T";
              exec = "teams-for-linux";
              workspace = "2";
            }
            {
              key = "S";
              exec = "spotify";
              workspace = "3";
            }
            {
              key = "D";
              exec = "discord";
              workspace = "4";
            }
          ];
    };
  };

  home = {
    stateVersion = "25.05";

    packages = with pkgs; [
      # GUI
      discord
      obsidian
      slack
      teams-for-linux
      vscode

      # Secrets / media
      doppler
      ffmpeg-full
      juce
      silicon
    ];
  };
}
