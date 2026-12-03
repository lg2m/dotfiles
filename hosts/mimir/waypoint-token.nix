# Token for the Waypoint-Interactive runners (./waypoint-runner.nix), from
# sops (`github-runner/waypoint`).
{ lib, config, ... }:
let
  runners = [
    "waypoint-mimir"
    "waypoint-mimir-full"
  ];
  key = "github-runner/waypoint";
in
{
  sops.secrets.${key}.restartUnits = map (n: "github-runner-${n}.service") runners;
  services.github-runners = lib.genAttrs runners (_: {
    tokenFile = config.sops.secrets.${key}.path;
  });
}
