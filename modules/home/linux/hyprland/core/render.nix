# Renders my.hyprland.* into wayland.windowManager.hyprland.settings, which
# Home Manager writes as ~/.config/hypr/hyprland.lua (Hyprland >= 0.57 reads
# only Lua). Also validates binds and sets the Wayland session environment.
{
  lib,
  config,
  ...
}:
let
  cfg = config.my.hyprland;
  toLua = lib.generators.toLua { multiline = false; };
  inline = lib.generators.mkLuaInline;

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

  duplicateKeys = lib.filter (k: lib.count (b: b.keys == k) cfg.binds > 1) (
    lib.unique (map (b: b.keys) cfg.binds)
  );

  nonEmpty = name: list: lib.optionalAttrs (list != [ ]) { ${name} = list; };

  waylandEnv = {
    ELECTRON_OZONE_PLATFORM_HINT = "auto";
    MOZ_ENABLE_WAYLAND = "1";
    NIXOS_OZONE_WL = "1";
    QT_QPA_PLATFORM = "wayland;xcb";
    SDL_VIDEODRIVER = "wayland,x11";
  };
in
{
  config = lib.mkIf cfg.enable {
    assertions =
      map (b: {
        assertion = (b.exec == null) != (b.dispatcher == null);
        message = "my.hyprland.binds: '${b.keys}' must set exactly one of `exec` or `dispatcher`.";
      }) cfg.binds
      ++ [
        {
          assertion = duplicateKeys == [ ];
          message = "my.hyprland.binds: key combos bound more than once: ${lib.concatStringsSep ", " duplicateKeys}";
        }
      ];

    # Replace a hand-written hyprland.lua (e.g. the upstream example) on first switch.
    xdg.configFile."hypr/hyprland.lua".force = true;

    home.sessionVariables = waylandEnv;
    # Apps launched by systemd user services (e.g. Vicinae) never see shell
    # session vars; without NIXOS_OZONE_WL, Electron apps fall back to X11.
    systemd.user.sessionVariables = waylandEnv;

    wayland.windowManager.hyprland = {
      enable = true;
      configType = "lua";
      systemd.enable = true;
      plugins = cfg.pluginPackages;
      settings = {
        bind = map renderBind cfg.binds;
        config = cfg.settings;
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
      // nonEmpty "monitor" cfg.monitors
      // nonEmpty "window_rule" cfg.windowRules
      // nonEmpty "workspace_rule" cfg.workspaceRules
      // nonEmpty "layer_rule" cfg.layerRules;
    };
  };
}
