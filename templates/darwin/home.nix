# TEMPLATE: Home Manager for a Mac.
_: {
  imports = [
    ../../users/zmeyer/home.nix
    ../../profiles/home/dev.nix
    ../../profiles/home/gui.nix
  ];

  home.stateVersion = "25.05";
}
