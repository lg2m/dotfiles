{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.my.hyprland;
  toLua = lib.generators.toLua { multiline = false; };
  inline = lib.generators.mkLuaInline;

  appOptions = lib.types.submodule {
    options = {
      terminal = lib.mkOption {
        type = lib.types.str;
        default = "ghostty";
        description = "Terminal command used by Hyprland keybindings.";
      };

      browser = lib.mkOption {
        type = lib.types.str;
        default = "xdg-open";
        description = "Browser command used by Hyprland keybindings.";
      };

      spotify = lib.mkOption {
        type = lib.types.str;
        default = "spotify";
        description = "Spotify command used by Hyprland keybindings.";
      };

      discord = lib.mkOption {
        type = lib.types.str;
        default = "discord";
        description = "Discord command used by Hyprland keybindings.";
      };

      teams = lib.mkOption {
        type = lib.types.str;
        default = "teams-for-linux";
        description = "Teams command used by Hyprland keybindings.";
      };
    };
  };

  bindType = lib.types.submodule {
    options = {
      keys = lib.mkOption {
        type = lib.types.str;
        example = "SUPER + SHIFT + Q";
        description = "Key combo in Hyprland Lua syntax (`MOD + MOD + key`).";
      };
      exec = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Shell command to run (`hl.dsp.exec_cmd`).";
      };
      execRules = lib.mkOption {
        type = lib.types.attrsOf (
          lib.types.oneOf [
            lib.types.str
            lib.types.int
            lib.types.bool
          ]
        );
        default = { };
        example = {
          workspace = "5 silent";
        };
        description = "Window rule effects applied to the window spawned by `exec`.";
      };
      dispatcher = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        example = "hl.dsp.window.close()";
        description = ''
          Raw Lua expression: a dispatcher (`hl.dsp.window.close()`) or a
          `function() ... end` body for binds that need logic. Mutually
          exclusive with `exec`.
        '';
      };
      flags = lib.mkOption {
        type = lib.types.attrsOf lib.types.bool;
        default = { };
        example = {
          repeating = true;
        };
        description = "Bind flags (`hl.bind` options table).";
      };
    };
  };

  luaTable = lib.types.attrsOf lib.types.anything;

  inherit (cfg) mod;
  theme = config.my.theme;
  c = theme.colors;
  rgba = color: alpha: "rgba(${color}${alpha})";

  # Look and feel. Everything here derives from my.theme so the compositor
  # matches the bar, notifications and launcher.
  lookConfig = {
    general = {
      gaps_in = theme.gap / 2;
      gaps_out = theme.gap * 2;
      border_size = 2;
      col = {
        active_border = {
          colors = [
            (rgba c.iris "ff")
            (rgba c.foam "ff")
          ];
          angle = 45;
        };
        inactive_border = rgba c.highlightMed "aa";
      };
      resize_on_border = true;
      inherit (cfg) layout;
    };

    decoration = {
      rounding = theme.radius;
      rounding_power = 2;
      dim_special = 0.3;
      shadow = {
        enabled = true;
        range = 24;
        render_power = 3;
        color = rgba "000000" "55";
        color_inactive = rgba "000000" "22";
      };
      blur = {
        enabled = true;
        size = 6;
        passes = 3;
        noise = 2.0e-2;
        vibrancy = 0.17;
        popups = true;
        special = true;
        xray = false;
      };
    };

    animations.enabled = true;

    scrolling = {
      # Two 50% columns on 32:9 is two 16:9 windows; cycle with SUPER+R.
      column_width = 0.5;
      fullscreen_on_one_column = false;
      focus_fit_method = 1;
      explicit_column_widths = "0.333, 0.5, 0.667, 1.0";
    };

    dwindle.preserve_split = true;

    input = {
      follow_mouse = 1;
      sensitivity = 0;
    };

    cursor = {
      no_hardware_cursors = 1;
      warp_on_monitor_change = true;
    };

    misc = {
      force_default_wallpaper = 0;
      disable_hyprland_logo = true;
      disable_splash_rendering = true;
      focus_on_activate = true;
      animate_manual_resizes = true;
      animate_mouse_windowdragging = true;
    };

    binds.movefocus_cycles_fullscreen = true;
  };

  curves = [
    {
      _args = [
        "easeOutQuint"
        {
          type = "bezier";
          points = [
            [
              0.23
              1
            ]
            [
              0.32
              1
            ]
          ];
        }
      ];
    }
    {
      _args = [
        "almostLinear"
        {
          type = "bezier";
          points = [
            [
              0.5
              0.5
            ]
            [
              0.75
              1
            ]
          ];
        }
      ];
    }
    {
      _args = [
        "quick"
        {
          type = "bezier";
          points = [
            [
              0.15
              0
            ]
            [
              0.1
              1
            ]
          ];
        }
      ];
    }
    {
      _args = [
        "snappy"
        {
          type = "spring";
          mass = 1;
          stiffness = 280;
          damping = 26;
        }
      ];
    }
  ];

  anim =
    leaf: speed: curve: style:
    {
      inherit leaf speed;
      enabled = true;
    }
    // (if curve == "snappy" then { spring = curve; } else { bezier = curve; })
    // lib.optionalAttrs (style != null) { inherit style; };

  animations = [
    (anim "global" 8 "easeOutQuint" null)
    (anim "border" 5 "easeOutQuint" null)
    (anim "windows" 4.5 "snappy" null)
    (anim "windowsIn" 4 "snappy" "popin 87%")
    (anim "windowsOut" 1.5 "almostLinear" "popin 87%")
    (anim "windowsMove" 4 "snappy" null)
    (anim "fade" 3 "quick" null)
    (anim "fadeIn" 1.7 "almostLinear" null)
    (anim "fadeOut" 1.5 "almostLinear" null)
    (anim "layers" 3.8 "easeOutQuint" null)
    (anim "layersIn" 4 "easeOutQuint" "fade")
    (anim "layersOut" 1.5 "almostLinear" "fade")
    (anim "workspaces" 4 "snappy" "slidefade 15%")
    (anim "specialWorkspace" 4 "snappy" "slidefadevert 20%")
  ];

  # SUPER+F1: drop gaps/blur/animations for games, again to restore.
  gameModeToggle = ''
    function()
      if _G.__my_game_mode then
        _G.__my_game_mode = false
        hl.dispatch(hl.dsp.reload_config())
        return
      end
      _G.__my_game_mode = true
      hl.config({
        general = { gaps_in = 0, gaps_out = 0, border_size = 0 },
        animations = { enabled = false },
        decoration = { rounding = 0, shadow = { enabled = false }, blur = { enabled = false } },
      })
    end'';

  layoutBinds =
    if cfg.layout == "scrolling" then
      [
        {
          keys = "${mod} + R";
          dispatcher = ''hl.dsp.layout("colresize +conf")'';
        }
        {
          keys = "${mod} + C";
          dispatcher = ''hl.dsp.layout("center")'';
        }
        {
          keys = "${mod} + period";
          dispatcher = ''hl.dsp.layout("swapcol r")'';
        }
        {
          keys = "${mod} + comma";
          dispatcher = ''hl.dsp.layout("swapcol l")'';
        }
        {
          keys = "${mod} + M";
          dispatcher = ''hl.dsp.layout("consume_or_expel prev")'';
        }
      ]
    else
      [
        {
          keys = "${mod} + R";
          dispatcher = ''hl.dsp.layout("togglesplit")'';
        }
      ];

  resizeBinds =
    lib.mapAttrsToList
      (key: xy: {
        keys = "${mod} + CTRL + ${key}";
        dispatcher = "hl.dsp.window.resize({ x = ${toString (builtins.elemAt xy 0)}, y = ${toString (builtins.elemAt xy 1)}, relative = true })";
        flags.repeating = true;
      })
      {
        H = [
          (-40)
          0
        ];
        L = [
          40
          0
        ];
        K = [
          0
          (-40)
        ];
        J = [
          0
          40
        ];
      };

  mediaBinds = map (b: b // { flags.locked = true; }) [
    {
      keys = "XF86AudioPlay";
      exec = "playerctl play-pause";
    }
    {
      keys = "XF86AudioPause";
      exec = "playerctl play-pause";
    }
    {
      keys = "XF86AudioNext";
      exec = "playerctl next";
    }
    {
      keys = "XF86AudioPrev";
      exec = "playerctl previous";
    }
  ];

  renderAction =
    b:
    if b.exec != null then
      inline "hl.dsp.exec_cmd(${toLua b.exec}${
        lib.optionalString (b.execRules != { }) ", ${toLua b.execRules}"
      })"
    else
      inline b.dispatcher;

  renderBind = b: {
    _args = [
      b.keys
      (renderAction b)
    ]
    ++ lib.optional (b.flags != { }) b.flags;
  };

  startupHook = inline (
    "function()\n" + lib.concatMapStrings (c: "  hl.exec_cmd(${toLua c})\n") cfg.startup + "end"
  );

  workspaceBinds = lib.concatLists (
    lib.genList (
      i:
      let
        ws = i + 1;
        key = if ws == 10 then "0" else toString ws;
      in
      [
        {
          keys = "${mod} + ${key}";
          dispatcher = "hl.dsp.focus({ workspace = ${toString ws} })";
        }
        {
          keys = "${mod} + SHIFT + ${key}";
          dispatcher = "hl.dsp.window.move({ workspace = ${toString ws}, follow = true })";
        }
      ]
    ) 10
  );

  directions = {
    H = "left";
    J = "down";
    K = "up";
    L = "right";
  };

  directionBinds = lib.concatLists (
    lib.mapAttrsToList (key: dir: [
      {
        keys = "${mod} + ${key}";
        dispatcher = ''hl.dsp.focus({ direction = "${dir}" })'';
      }
      {
        keys = "${mod} + SHIFT + ${key}";
        dispatcher = ''hl.dsp.window.move({ direction = "${dir}" })'';
      }
    ]) directions
  );

  coreBinds = [
    {
      keys = "${mod} + RETURN";
      exec = cfg.apps.terminal;
      execRules.workspace = "5 silent";
    }
    {
      keys = "${mod} + B";
      exec = cfg.apps.browser;
      execRules.workspace = "1 silent";
    }
    {
      keys = "${mod} + S";
      exec = cfg.apps.spotify;
      execRules.workspace = "3 silent";
    }
    {
      keys = "${mod} + D";
      exec = cfg.apps.discord;
      execRules.workspace = "4 silent";
    }
    {
      keys = "${mod} + T";
      exec = cfg.apps.teams;
      execRules.workspace = "2 silent";
    }
    {
      keys = "${mod} + SHIFT + E";
      dispatcher = "hl.dsp.exit()";
    }
    {
      keys = "${mod} + CTRL + R";
      exec = "hyprctl reload";
    }
    {
      keys = "${mod} + SHIFT + Q";
      dispatcher = "hl.dsp.window.close()";
    }
    {
      keys = "${mod} + F";
      dispatcher = ''hl.dsp.window.fullscreen({ mode = "fullscreen" })'';
    }
    {
      keys = "${mod} + SHIFT + SPACE";
      dispatcher = "hl.dsp.window.float()";
    }
    {
      keys = "${mod} + bracketright";
      dispatcher = ''hl.dsp.focus({ workspace = "e+1" })'';
    }
    {
      keys = "${mod} + bracketleft";
      dispatcher = ''hl.dsp.focus({ workspace = "e-1" })'';
    }
    {
      keys = "${mod} + mouse_down";
      dispatcher = ''hl.dsp.focus({ workspace = "e+1" })'';
    }
    {
      keys = "${mod} + mouse_up";
      dispatcher = ''hl.dsp.focus({ workspace = "e-1" })'';
    }
  ]
  ++ directionBinds;
in
{
  options.my.hyprland = {
    enable = lib.mkEnableOption "Enable shared Hyprland user session config.";

    mod = lib.mkOption {
      type = lib.types.str;
      default = "SUPER";
      description = "Main modifier used by the shared keybindings.";
    };

    apps = lib.mkOption {
      type = appOptions;
      default = { };
      description = "Application commands used by the shared Hyprland session.";
    };

    startup = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Commands run once when Hyprland starts (`hyprland.start` event).";
    };

    binds = lib.mkOption {
      type = lib.types.listOf bindType;
      default = [ ];
      description = "Keybindings. Components and hosts append to this list.";
    };

    monitors = lib.mkOption {
      type = lib.types.listOf luaTable;
      default = [ ];
      example = [
        {
          output = "";
          mode = "preferred";
          position = "auto";
          scale = 1;
        }
      ];
      description = "`hl.monitor` specs.";
    };

    windowRules = lib.mkOption {
      type = lib.types.listOf luaTable;
      default = [ ];
      example = [
        {
          match.class = "^(pavucontrol)$";
          float = true;
        }
      ];
      description = "`hl.window_rule` specs.";
    };

    workspaceRules = lib.mkOption {
      type = lib.types.listOf luaTable;
      default = [ ];
      description = "`hl.workspace_rule` specs.";
    };

    layerRules = lib.mkOption {
      type = lib.types.listOf luaTable;
      default = [ ];
      example = [
        {
          match.namespace = "^eww-bar$";
          blur = true;
        }
      ];
      description = "`hl.layer_rule` specs (bars, launchers, notifications).";
    };

    layout = lib.mkOption {
      type = lib.types.enum [
        "dwindle"
        "master"
        "scrolling"
        "monocle"
      ];
      default = "dwindle";
      description = "Default tiling layout. `scrolling` suits ultrawide monitors.";
    };

    pluginPackages = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ ];
      description = "Hyprland plugins (from `pkgs.hyprlandPlugins`, built against the same Hyprland).";
    };

    extraConfig = lib.mkOption {
      type = lib.types.attrsOf lib.types.anything;
      default = { };
      description = "Extra `hl.config` values merged over the look-and-feel defaults.";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = pkgs.stdenv.hostPlatform.isLinux;
        message = "my.hyprland currently targets Linux/Home Manager environments only.";
      }
    ]
    ++ map (b: {
      assertion = (b.exec == null) != (b.dispatcher == null);
      message = "my.hyprland.binds: '${b.keys}' must set exactly one of `exec` or `dispatcher`.";
    }) cfg.binds
    ++ (
      let
        dups = lib.filter (k: lib.count (b: b.keys == k) cfg.binds > 1) (
          lib.unique (map (b: b.keys) cfg.binds)
        );
      in
      [
        {
          assertion = dups == [ ];
          message = "my.hyprland.binds: key combos bound more than once: ${lib.concatStringsSep ", " dups}";
        }
      ]
    );

    my.hyprland = {
      binds =
        coreBinds
        ++ workspaceBinds
        ++ layoutBinds
        ++ resizeBinds
        ++ mediaBinds
        ++ [
          {
            keys = "${mod} + grave";
            dispatcher = ''hl.dsp.workspace.toggle_special("scratch")'';
          }
          {
            keys = "${mod} + SHIFT + grave";
            dispatcher = ''hl.dsp.window.move({ workspace = "special:scratch", follow = false })'';
          }
          {
            keys = "${mod} + P";
            dispatcher = "hl.dsp.window.pin()";
          }
          {
            keys = "${mod} + F1";
            dispatcher = gameModeToggle;
          }
          {
            keys = "${mod} + mouse:272";
            dispatcher = "hl.dsp.window.drag()";
            flags.mouse = true;
          }
          {
            keys = "${mod} + mouse:273";
            dispatcher = "hl.dsp.window.resize()";
            flags.mouse = true;
          }
        ];

      windowRules = [
        {
          name = "suppress-maximize";
          match.class = ".*";
          suppress_event = "maximize";
        }
        {
          name = "float-utilities";
          match.class = "^(pavucontrol|org.pulseaudio.pavucontrol|nm-connection-editor|blueman-manager|com.saivert.pwvucontrol|hyprland-share-picker|xdg-desktop-portal-gtk)$";
          float = true;
          center = true;
          size = "900 600";
        }
        {
          name = "float-dialogs";
          match.title = "^(Open File|Open Folder|Save As|Select a File|Choose Files|File Upload|Library)(.*)$";
          float = true;
          center = true;
        }
        {
          name = "pip";
          match.title = "^(Picture-in-Picture|Picture in picture)$";
          float = true;
          pin = true;
          keep_aspect_ratio = true;
          move = "monitor_w-window_w-32 monitor_h-window_h-32";
          size = "640 360";
        }
        {
          name = "games-no-decor";
          match.content = "game";
          no_blur = true;
          no_shadow = true;
          no_anim = true;
        }
        {
          name = "fix-xwayland-drags";
          match = {
            class = "^$";
            title = "^$";
            xwayland = true;
            float = true;
            fullscreen = false;
            pin = false;
          };
          no_focus = true;
        }
      ];
    };

    xdg.configFile."hypr/hyprland.lua".force = lib.mkForce true;

    home.sessionVariables = {
      ELECTRON_OZONE_PLATFORM_HINT = "auto";
      MOZ_ENABLE_WAYLAND = "1";
      NIXOS_OZONE_WL = "1";
      QT_QPA_PLATFORM = "wayland;xcb";
      SDL_VIDEODRIVER = "wayland,x11";
    };

    # Hyprland >= 0.57 only reads hyprland.lua (hyprlang support was removed).
    wayland.windowManager.hyprland = {
      enable = true;
      configType = "lua";
      systemd.enable = true;
      plugins = cfg.pluginPackages;
      settings = {
        bind = map renderBind cfg.binds;
        config = lib.recursiveUpdate lookConfig cfg.extraConfig;
        curve = curves;
        animation = animations;
      }
      // lib.optionalAttrs (cfg.startup != [ ]) {
        on = [
          {
            _args = [
              "hyprland.start"
              startupHook
            ];
          }
        ];
      }
      // lib.optionalAttrs (cfg.monitors != [ ]) {
        monitor = cfg.monitors;
      }
      // lib.optionalAttrs (cfg.windowRules != [ ]) {
        window_rule = cfg.windowRules;
      }
      // lib.optionalAttrs (cfg.workspaceRules != [ ]) {
        workspace_rule = cfg.workspaceRules;
      }
      // lib.optionalAttrs (cfg.layerRules != [ ]) {
        layer_rule = cfg.layerRules;
      };
    };
  };
}
