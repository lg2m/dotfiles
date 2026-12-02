# Terminal eye candy for screenshots and the daily glance: fastfetch with
# a themed layout, cava visualizer, spotify-player, pipes/bonsai/clock.
{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.my.rice;
  theme = config.my.theme;
  inherit (theme) hex;
  q = s: "'${s}'";
in
{
  options.my.rice = {
    enable = lib.mkEnableOption "themed terminal eye candy (fastfetch, cava, spotify-player, pipes-rs, cbonsai)";
  };

  config = lib.mkIf cfg.enable {
    programs = {
      fastfetch = {
        enable = true;
        settings = {
          logo = {
            source = "nixos_small";
            padding = {
              top = 1;
              right = 3;
            };
            color = {
              "1" = "magenta";
              "2" = "cyan";
            };
          };
          display = {
            separator = "  ";
            color = {
              keys = "magenta";
              title = "cyan";
            };
            key.width = 12;
          };
          modules = [
            "break"
            {
              type = "title";
              format = "{user-name}@{host-name}";
            }
            {
              type = "custom";
              format = "┌──────────────────────────────────────────┐";
            }
            {
              type = "os";
              key = " os";
            }
            {
              type = "kernel";
              key = " kernel";
            }
            {
              type = "wm";
              key = " wm";
            }
            {
              type = "shell";
              key = " shell";
            }
            {
              type = "terminal";
              key = " term";
            }
            {
              type = "terminalfont";
              key = " font";
            }
            {
              type = "packages";
              key = "󰏖 pkgs";
            }
            {
              type = "custom";
              format = "├──────────────────────────────────────────┤";
            }
            {
              type = "cpu";
              key = " cpu";
            }
            {
              type = "gpu";
              key = "󰢮 gpu";
            }
            {
              type = "memory";
              key = " mem";
            }
            {
              type = "uptime";
              key = "󰅐 uptime";
            }
            {
              type = "custom";
              format = "└──────────────────────────────────────────┘";
            }
            {
              type = "colors";
              symbol = "circle";
              paddingLeft = 2;
            }
          ];
        };
      };

      cava = {
        enable = true;
        settings = {
          general = {
            framerate = 144;
            bar_width = 2;
            bar_spacing = 1;
            sensitivity = 100;
          };
          input.method = if pkgs.stdenv.hostPlatform.isDarwin then "portaudio" else "pipewire";
          smoothing.noise_reduction = 77;
          color = {
            gradient = 1;
            gradient_count = 4;
            gradient_color_1 = q hex.pine;
            gradient_color_2 = q hex.foam;
            gradient_color_3 = q hex.iris;
            gradient_color_4 = q hex.love;
          };
        };
      };

      spotify-player = {
        enable = true;
        settings = {
          theme = "rose-pine";
          enable_media_control = true;
          border_type = "Rounded";
          progress_bar_type = "Line";
          playback_window_position = "Top";
          cover_img_length = 9;
          cover_img_width = 5;
          copy_command = {
            command = if pkgs.stdenv.hostPlatform.isDarwin then "pbcopy" else "wl-copy";
            args = [ ];
          };
          device = {
            name = "spotify-player";
            audio_cache = true;
            normalization = true;
          };
        };
        themes = [
          {
            name = "rose-pine";
            palette = {
              background = hex.base;
              foreground = hex.text;
              black = hex.overlay;
              red = hex.love;
              green = hex.pine;
              yellow = hex.gold;
              blue = hex.foam;
              magenta = hex.iris;
              cyan = hex.rose;
              white = hex.text;
              bright_black = hex.muted;
              bright_red = hex.love;
              bright_green = hex.pine;
              bright_yellow = hex.gold;
              bright_blue = hex.foam;
              bright_magenta = hex.iris;
              bright_cyan = hex.rose;
              bright_white = hex.text;
            };
            component_style = {
              block_title.fg = "Magenta";
              border.fg = "BrightBlack";
              playback_track.fg = "Cyan";
              playback_artists.fg = "Blue";
              playback_album.fg = "Yellow";
              playback_metadata.fg = "BrightBlack";
              playback_progress_bar = {
                bg = "BrightBlack";
                fg = "Magenta";
              };
              current_playing = {
                fg = "Cyan";
                modifiers = [ "Bold" ];
              };
              page_desc = {
                fg = "Cyan";
                modifiers = [ "Bold" ];
              };
              table_header.fg = "Blue";
              selection = {
                bg = "Black";
                modifiers = [ "Bold" ];
              };
            };
          }
        ];
      };
    };

    home.packages =
      with pkgs;
      [
        pipes-rs
        cbonsai
      ]
      # Marked broken on darwin in nixpkgs.
      ++ lib.optionals stdenv.hostPlatform.isLinux [ tty-clock ]
      ++ [ cmatrix ];
  };
}
