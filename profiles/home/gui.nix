# Graphical session on any OS, whoever owns the desktop: fonts, terminal,
# desktop apps. Desktop profiles (profiles/desktop/*/home.nix) import this;
# hosts without a managed desktop (corp laptop, Mac) import it directly.
{ lib, pkgs, ... }:
{
  my = {
    fonts.enable = lib.mkDefault true;
    ghostty.enable = lib.mkDefault true;
    rice.enable = lib.mkDefault true;
    rex.client.enable = lib.mkDefault pkgs.stdenv.hostPlatform.isLinux;
  };

  home.packages = with pkgs; [
    audacity
    spotify
  ];
}
