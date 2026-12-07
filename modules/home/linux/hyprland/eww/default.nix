{
  lib,
  config,
  pkgs,
  ...
}:
let
  hyprCfg = config.my.hyprland;
  cfg = config.my.hyprland.eww;

  script =
    name: runtimeInputs:
    pkgs.writeShellApplication {
      name = "eww-${name}";
      inherit runtimeInputs;
      # Long-running listeners: keep going when one command fails.
      bashOptions = [ ];
      text = builtins.readFile ./scripts/eww-${name}.sh;
    };

  scripts = {
    hypr = script "hypr" [
      config.wayland.windowManager.hyprland.finalPackage
      pkgs.socat
      pkgs.jq
      pkgs.git
      pkgs.procps
      pkgs.coreutils
    ];
    volume = script "volume" [
      pkgs.wireplumber
      pkgs.pulseaudio # pactl subscribe
      pkgs.gawk
    ];
    media = script "media" [
      pkgs.playerctl
      pkgs.jq
    ];
    stats = script "stats" [
      pkgs.gawk
      pkgs.iproute2
      pkgs.procps
      pkgs.mako
      pkgs.gnugrep
      pkgs.coreutils
    ];
    battery = script "battery" [ ];
    toggle = script "toggle" [
      cfg.package
      pkgs.gnugrep
    ];
    open = script "open" [
      cfg.package
      pkgs.coreutils
    ];
  };

  substituted = removeAttrs scripts [ "open" ];
  theme = config.my.theme;
  # Volume right-click: wiremix when the TUIs are on, else pavucontrol.
  mixer =
    if hyprCfg.services.tui.enable then
      lib.getExe hyprCfg.services.tui.mixer
    else
      lib.getExe pkgs.pavucontrol;
  outerGap = theme.gap * 2;
  barHeight = 34;
  # Bar/popup geometry follows the window gaps so the bar lines up with tiles.
  layout = {
    gap = toString outerGap;
    barHeight = toString barHeight;
    popupX = toString (outerGap + 48);
    popupY = toString (outerGap + barHeight + theme.gap);
  };
  substitutions = lib.mapAttrs (_: lib.getExe) substituted // layout // { inherit mixer; };
  yuck = pkgs.writeText "eww.yuck" (
    builtins.replaceStrings (map (n: "@${n}@") (
      lib.attrNames substitutions
    )) (lib.attrValues substitutions) (builtins.readFile ./eww.yuck)
  );

  themeScss = pkgs.writeText "_theme.scss" (
    lib.concatStrings (
      lib.mapAttrsToList (name: value: "$" + camelToKebab name + ": ${value};\n") theme.hex
    )
    + ''
      $font-mono: "${theme.fonts.mono.name}";
      $radius-outer: ${toString theme.radius}px;
      $gap-outer: ${toString outerGap}px;
      $surface-alpha: ${toString theme.opacity};
    ''
  );

  # highlightMed -> highlight-med
  camelToKebab =
    s:
    lib.concatMapStrings (ch: if ch != lib.toLower ch then "-${lib.toLower ch}" else ch) (
      lib.stringToCharacters s
    );

  ewwCmd = lib.getExe cfg.package;
in
{
  options.my.hyprland.eww = {
    enable = lib.mkEnableOption "Enable Eww bar for Hyprland sessions.";

    package = lib.mkPackageOption pkgs "eww" { };
  };

  config = lib.mkIf (hyprCfg.enable && cfg.enable) {
    home.packages = [
      cfg.package
      pkgs.playerctl
    ];

    xdg.configFile = {
      "eww/eww.yuck".source = yuck;
      "eww/eww.scss".source = ./eww.scss;
      "eww/_theme.scss".source = themeScss;
    };

    # Run as a user service so it starts with the session, restarts on crash,
    # and restarts automatically on `home-manager switch` when the config changes.
    #
    #   systemctl --user restart eww     # full restart
    #   eww reload                       # reload config in place
    #   Super+Shift+B                    # restart (keybind below)
    systemd.user.services.eww = {
      Unit = {
        Description = "Eww bar";
        Documentation = "https://elkowar.github.io/eww/";
        PartOf = [ "graphical-session.target" ];
        After = [ "graphical-session.target" ];
        Requisite = [ "graphical-session.target" ];
        X-Restart-Triggers = [
          "${yuck}"
          "${./eww.scss}"
          "${themeScss}"
        ];
      };
      Service = {
        ExecStart = "${ewwCmd} daemon --no-daemonize";
        ExecStartPost = lib.getExe scripts.open;
        ExecReload = "${ewwCmd} reload";
        ExecStop = "${ewwCmd} kill";
        Restart = "on-failure";
        RestartSec = 2;
      };
      Install.WantedBy = [ "graphical-session.target" ];
    };

    my.hyprland.layerRules = [
      {
        name = "blur-eww";
        match.namespace = "^eww-(bar|popup)$";
        blur = true;
        ignore_alpha = 0.3;
      }
    ];

    my.hyprland.binds = [
      {
        keys = "${hyprCfg.mod} + SHIFT + B";
        exec = "systemctl --user restart eww";
      }
      {
        keys = "${hyprCfg.mod} + N";
        exec = "makoctl mode -t do-not-disturb";
      }
    ];
  };
}
