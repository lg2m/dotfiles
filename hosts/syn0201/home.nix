# syn0201: corp-managed Linux laptop, standalone Home Manager.
# The OS, ghostty and desktop are managed by IT; we only own ~.
{ config, pkgs, ... }:
{
  imports = [
    ../../users/zmeyer/home.nix
    ../../profiles/home/dev.nix
    ../../profiles/home/gui.nix
  ];

  my = {
    ghostty = {
      enable = true;
      installPackage = false; # corp-installed; manage config only
    };
    rice.enable = false;
    # A Nix-built Vulkan app can't find the distro's GPU driver without nixGL.
    rex.client.enable = false;
  };

  programs.home-manager.enable = true;

  home = {
    stateVersion = "25.05";
    sessionVariables = {
      SHELL = "${config.home.profileDirectory}/bin/zsh";
      TERMINAL = "ghostty";
    };
    packages = [ pkgs.flameshot ];
  };
}
