# Session-wide keybindings. Component modules add their own binds next to the
# feature they control; these are the ones every Hyprland session gets.
{
  lib,
  config,
  ...
}:
let
  cfg = config.my.hyprland;
  inherit (cfg) mod;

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
      keys = "${mod} + SHIFT + E";
      dispatcher = "hl.dsp.exit()";
    }
    {
      keys = "${mod} + CTRL + R";
      dispatcher = "hl.dsp.reload_config()";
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

  resizeBinds = lib.mapAttrsToList (key: xy: {
    keys = "${mod} + CTRL + ${key}";
    dispatcher = "hl.dsp.window.resize({ x = ${toString xy.x}, y = ${toString xy.y}, relative = true })";
    flags.repeating = true;
  }) (lib.mapAttrs (_: dir: resizeStep.${dir}) directions);

  resizeStep = {
    left = {
      x = -40;
      y = 0;
    };
    right = {
      x = 40;
      y = 0;
    };
    up = {
      x = 0;
      y = -40;
    };
    down = {
      x = 0;
      y = 40;
    };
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

  miscBinds = [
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
in
{
  config = lib.mkIf cfg.enable {
    my.hyprland.binds =
      coreBinds ++ workspaceBinds ++ layoutBinds ++ resizeBinds ++ mediaBinds ++ miscBinds;
  };
}
