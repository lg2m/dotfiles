# Baseline for every Mac.
{ lib, config, ... }:
{
  my = {
    core.enable = lib.mkDefault true;
    macos.enable = lib.mkDefault true;
    # Determinate manages the daemon itself (see my.core.determinateNix).
    nix.enable = lib.mkDefault (!config.my.core.determinateNix);
  };

  programs.zsh.enable = lib.mkDefault true;
  time.timeZone = lib.mkDefault "America/Los_Angeles";
}
