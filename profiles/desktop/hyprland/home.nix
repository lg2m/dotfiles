# Hyprland desktop, Home Manager half. Pair with ./nixos.nix.
# Monitors/startup are machine-specific: set my.hyprland.* in the host.
{ lib, ... }:
{
  imports = [ ../../home/gui.nix ];

  home.file."Pictures/wallpapers".source = ../../../wallpapers;

  my = {
    appearance.enable = lib.mkDefault true;

    hyprland = {
      enable = lib.mkDefault true;
      clipboard.enable = lib.mkDefault true;
      eww.enable = lib.mkDefault true;
      hypridle.enable = lib.mkDefault true;
      hyprlock.enable = lib.mkDefault true;
      mako.enable = lib.mkDefault true;
      screenshot.enable = lib.mkDefault true;
      awww.enable = lib.mkDefault true;
      vicinae.enable = lib.mkDefault true;

      services = {
        polkit.enable = lib.mkDefault true;
        osd.enable = lib.mkDefault true;
        sunset.enable = lib.mkDefault true;
        picker.enable = lib.mkDefault true;
      };

      plugins = {
        overview.enable = lib.mkDefault true;
      };
    };
  };
}
