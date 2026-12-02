# KDE Plasma 6 desktop, Home Manager half. Pair with ./nixos.nix.
# Plasma manages its own session config; this only adds the shared GUI bundle
# and the wallpaper collection.
_: {
  imports = [ ../../home/gui.nix ];

  home.file."Pictures/wallpapers".source = ../../../wallpapers;
}
