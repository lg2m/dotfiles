# Token for the Waypoint-Interactive runners (./waypoint-runner.nix): from
# sops (`github-runner/waypoint`) once mimir is enrolled, otherwise the
# hand-placed /etc/idle-ci/github-token.
{ lib, config, ... }:
let
  runners = [
    "waypoint-mimir"
    "waypoint-mimir-full"
  ];
  key = "github-runner/waypoint";
in
lib.mkIf config.my.secrets.enable {
  sops.secrets.${key}.restartUnits = map (n: "github-runner-${n}.service") runners;
  services.github-runners = lib.genAttrs runners (_: {
    tokenFile = config.sops.secrets.${key}.path;
  });
}
