# Registration tokens for both runner fleets. Before mimir is enrolled in sops
# (secrets/hosts/mimir.yaml missing) they are hand-placed, root-only files;
# afterwards they come from sops and the runners restart when a token changes.
#
#   fleet              sops key                  hand-placed fallback
#   veyr-lang          github-runner/token       /etc/github-runner/mimir.token
#   Waypoint (both)    github-runner/waypoint    /etc/idle-ci/github-token
{ lib, config, ... }:
let
  fromSops = config.my.secrets.enable;

  # Keep in sync with ./github-runners.nix and ./waypoint-runner.nix.
  fleets = {
    "github-runner/token" = {
      runners = [
        "mimir"
        "mimir-2"
        "mimir-3"
      ];
      fallback = "/etc/github-runner/mimir.token";
    };
    "github-runner/waypoint" = {
      runners = [
        "waypoint-mimir"
        "waypoint-mimir-full"
      ];
      fallback = "/etc/idle-ci/github-token";
    };
  };

  tokenFiles = lib.concatMapAttrs (
    key: fleet:
    lib.genAttrs fleet.runners (_: {
      tokenFile = if fromSops then config.sops.secrets.${key}.path else fleet.fallback;
    })
  ) fleets;
in
{
  services.github-runners = tokenFiles;

  sops.secrets = lib.mkIf fromSops (
    lib.mapAttrs (_: fleet: {
      restartUnits = map (n: "github-runner-${n}.service") fleet.runners;
    }) fleets
  );

  systemd.tmpfiles.rules = lib.mkIf (!fromSops) [ "d /etc/github-runner 0700 root root -" ];
}
