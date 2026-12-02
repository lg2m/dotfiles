# Gaming: Steam and Lutris. gamemode / gamescope are opt-in per host.
{ lib, ... }:
{
  my = {
    steam.enable = lib.mkDefault true;
    lutris.enable = lib.mkDefault true;
  };
}
