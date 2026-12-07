# A machine a human sits in front of: audio, bluetooth, fonts, GUI helpers.
# Pair with a desktop profile from profiles/desktop/.
{ lib, config, ... }:
let
  user = config.my.core.username;
  # Hosts whose Hyprland session uses the bluetui/wiremix TUIs don't need the
  # GTK applets (modules/home/linux/hyprland/services.nix).
  tuis = config.home-manager.users.${user}.my.hyprland.services.tui.enable or false;
in
{
  imports = [
    ./base.nix
    ./quiet-boot.nix
  ];

  my = {
    pipewire = {
      enable = lib.mkDefault true;
      pavucontrol = lib.mkDefault (!tuis);
    };
    zram.enable = lib.mkDefault true;
    onepassword = {
      enable = lib.mkDefault true;
      enableGUI = lib.mkDefault true;
    };
  };

  hardware.bluetooth.enable = lib.mkDefault true;
  services.blueman.enable = lib.mkDefault (!tuis);
  fonts.fontconfig.subpixel.rgba = lib.mkDefault "rgb";

  programs = {
    dconf.enable = lib.mkDefault true;
    # Run unpackaged binaries (uv, ruff, language servers that editors and
    # agents download) instead of failing on the stub loader.
    nix-ld.enable = lib.mkDefault true;
  };
}
