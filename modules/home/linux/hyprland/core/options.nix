# The my.hyprland.* interface. Components and hosts append structured data;
# ./render.nix turns it into hyprland.lua.
{ lib, ... }:
let
  luaTable = lib.types.attrsOf lib.types.anything;

  appOptions = lib.types.submodule {
    options = {
      terminal = lib.mkOption {
        type = lib.types.str;
        default = "rex-rune";
        description = "Terminal command used by Hyprland keybindings.";
      };

      browser = lib.mkOption {
        type = lib.types.str;
        default = "xdg-open";
        description = "Browser command used by Hyprland keybindings.";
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
in
{
  options.my.hyprland = {
    enable = lib.mkEnableOption "the shared Hyprland user session";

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

    settings = lib.mkOption {
      type = luaTable;
      default = { };
      example = {
        misc.allow_session_lock_restore = true;
        decoration.blur.passes = 2;
      };
      description = ''
        `hl.config` values. ./look.nix sets the look and feel at mkDefault
        priority, so components and hosts override individual leaves by
        setting them plainly.
      '';
    };
  };
}
