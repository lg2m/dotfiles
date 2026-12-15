{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ../../users/zmeyer/home.nix
    ../../profiles/home/dev.nix
    ../../profiles/home/docker.nix
    ../../profiles/desktop/hyprland/home.nix
  ];

  xdg.mimeApps.enable = true;
  my.browsers = {
    default = "helium";
    helium.enable = true;
    firefox.enable = true;
    ladybird.enable = true;
  };

  my.hyprland.settings.input.touchpad = {
    natural_scroll = true;
    tap_to_click = true;
  };
  wayland.windowManager.hyprland.settings.gesture = [
    {
      fingers = 3;
      direction = "horizontal";
      action = "workspace";
    }
  ];
  my.hyprland.binds = [
    {
      keys = "${config.my.hyprland.mod} + SHIFT + N";
      exec = "${lib.getExe pkgs.foot} ${pkgs.networkmanager}/bin/nmtui";
    }
  ];

  home.stateVersion = "26.11";
}
