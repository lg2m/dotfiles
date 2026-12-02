# User-side container tooling. Pair with profiles/nixos/docker.nix.
{ pkgs, ... }:
{
  home.packages = [ pkgs.docker-compose ];
}
