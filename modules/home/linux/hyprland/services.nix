# Small session daemons a Hyprland desktop needs but Hyprland doesn't ship:
# polkit agent, volume/brightness OSD, blue-light filter, colour picker.
{
  lib,
  config,
  pkgs,
  ...
}:
let
  hyprCfg = config.my.hyprland;
  cfg = config.my.hyprland.services;
  theme = config.my.theme;
  inherit (theme) hex;

  osd = "swayosd-client";

  swayosdStyle = pkgs.writeText "swayosd.css" ''
    window#osd {
      border-radius: ${toString theme.radius}px;
      border: 1px solid ${hex.highlightMed};
      background: alpha(${hex.surface}, ${toString theme.opacity});
    }
    window#osd #container {
      margin: 16px;
    }
    window#osd image,
    window#osd label {
      color: ${hex.text};
    }
    window#osd progressbar:disabled,
    window#osd image:disabled {
      opacity: 0.5;
    }
    window#osd progressbar,
    window#osd segmentedprogress {
      min-height: 6px;
      border-radius: 999px;
      background: transparent;
      border: none;
    }
    window#osd trough,
    window#osd segment {
      min-height: inherit;
      border-radius: inherit;
      border: none;
      background: alpha(${hex.highlightHigh}, 0.6);
    }
    window#osd progress,
    window#osd segment.active {
      min-height: inherit;
      border-radius: inherit;
      border: none;
      background: ${hex.iris};
    }
  '';
in
{
  options.my.hyprland.services = {
    polkit.enable = lib.mkEnableOption "hyprpolkitagent (GUI password prompts for pkexec/1Password/etc.)";
    osd.enable = lib.mkEnableOption "swayosd volume/brightness/caps-lock OSD on the media keys";
    sunset = {
      enable = lib.mkEnableOption "hyprsunset blue-light filter on a schedule";
      temperature = lib.mkOption {
        type = lib.types.int;
        default = 4500;
        description = "Evening colour temperature (K).";
      };
    };
    picker.enable = lib.mkEnableOption "hyprpicker colour picker (SUPER+SHIFT+C)";
  };

  config = lib.mkIf hyprCfg.enable (
    lib.mkMerge [
      (lib.mkIf cfg.polkit.enable {
        services.hyprpolkitagent.enable = true;
      })

      (lib.mkIf cfg.osd.enable {
        services.swayosd = {
          enable = true;
          stylePath = swayosdStyle;
          topMargin = 0.85;
        };

        my.hyprland = {
          binds =
            map
              (
                b:
                b
                // {
                  flags = (b.flags or { }) // {
                    locked = true;
                  };
                }
              )
              [
                {
                  keys = "XF86AudioRaiseVolume";
                  exec = "${osd} --output-volume raise --max-volume 100";
                  flags.repeating = true;
                }
                {
                  keys = "XF86AudioLowerVolume";
                  exec = "${osd} --output-volume lower";
                  flags.repeating = true;
                }
                {
                  keys = "XF86AudioMute";
                  exec = "${osd} --output-volume mute-toggle";
                }
                {
                  keys = "XF86AudioMicMute";
                  exec = "${osd} --input-volume mute-toggle";
                }
                {
                  keys = "XF86MonBrightnessUp";
                  exec = "${osd} --brightness raise";
                  flags.repeating = true;
                }
                {
                  keys = "XF86MonBrightnessDown";
                  exec = "${osd} --brightness lower";
                  flags.repeating = true;
                }
              ]
            ++ [
              {
                keys = "Caps_Lock";
                exec = "sleep 0.1 && ${osd} --caps-lock";
                flags = {
                  release = true;
                  locked = true;
                };
              }
            ];

          layerRules = [
            {
              name = "swayosd-blur";
              match.namespace = "^swayosd$";
              blur = true;
              ignore_alpha = 0.3;
            }
          ];
        };
      })

      (lib.mkIf cfg.sunset.enable {
        services.hyprsunset = {
          enable = true;
          settings.profile = [
            {
              time = "7:00";
              identity = true;
            }
            {
              time = "20:30";
              inherit (cfg.sunset) temperature;
            }
          ];
        };
      })

      (lib.mkIf cfg.picker.enable {
        home.packages = [ pkgs.hyprpicker ];
        my.hyprland.binds = [
          {
            keys = "${hyprCfg.mod} + SHIFT + C";
            exec = "hyprpicker --autocopy --notify --format=hex";
          }
        ];
      })
    ]
  );
}
