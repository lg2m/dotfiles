# thor: primary workstation (NVIDIA, Hyprland, gaming, dev).
{ config, ... }:
{
  imports = [
    ../../users/zmeyer/nixos.nix
    ../../profiles/nixos/workstation.nix
    ../../profiles/nixos/docker.nix
    ../../profiles/nixos/gaming.nix
    ../../profiles/desktop/hyprland/nixos.nix

    ./hardware.nix
    ./storage.nix
    ./networking.nix
  ];

  services.displayManager.autoLogin = {
    enable = true;
    user = config.my.core.username;
  };
  services.gnome.gnome-keyring.enable = true;
  services.gnome.gcr-ssh-agent.enable = false;
  # The root disk is small and shared with Steam and build scratch; journald
  # otherwise keeps up to 4G.
  services.journald.settings.Journal.SystemMaxUse = "1G";

  my = {
    networkmanager.merakiVpn = {
      enable = true;
      fromSops = true;
    };
    secrets.sshKeys = [
      "github"
      "gitlab"
      "mimir"
    ];
    nvidia = {
      enable = true;
      enable32Bit = true;
    };
  };

  system.stateVersion = "25.05";
}
