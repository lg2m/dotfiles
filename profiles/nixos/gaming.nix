# Gaming: Steam and Lutris.
{ lib, ... }:
{
  my = {
    steam.enable = lib.mkDefault true;
    lutris.enable = lib.mkDefault true;
  };
}
