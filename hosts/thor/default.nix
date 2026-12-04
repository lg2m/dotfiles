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
  # Agents leave tens of GB of scratch in /tmp; the systemd default keeps it
  # 10 days. Files read or written in the last 3 days are kept. 10-tmp sorts
  # before systemd's tmp.conf, so this line wins for /tmp.
  systemd.tmpfiles.settings."10-tmp"."/tmp".q = {
    mode = "1777";
    user = "root";
    group = "root";
    age = "3d";
  };

  my = {
    networkmanager.merakiVpn.enable = true;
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
