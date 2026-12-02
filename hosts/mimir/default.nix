# mimir: always-on AMD box. GitHub Actions runners, headless opencode server,
# Plasma for occasional local use.
{ config, ... }:
{
  imports = [
    ../../users/zmeyer/nixos.nix
    ../../profiles/nixos/workstation.nix
    ../../profiles/nixos/docker.nix
    ../../profiles/nixos/always-on.nix
    ../../profiles/desktop/plasma/nixos.nix

    ./hardware.nix
    ./github-runners.nix
    ./waypoint-runner.nix
    ./waypoint-token.nix
  ];

  boot.kernelModules = [ "uinput" ];

  # AMD graphics (in-kernel amdgpu driver)
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  services.openssh = {
    openFirewall = false; # reachable over tailscale only
    settings.AllowUsers = [ config.my.core.username ];
  };

  programs.mosh = {
    enable = true;
    openFirewall = false;
  };

  my.opencode-server = {
    enable = true;
    user = config.my.core.username;
  };

  system.stateVersion = "25.05";
}
