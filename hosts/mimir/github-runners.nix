# GitHub Actions runners on mimir: the shared resource slice, plus
# repository-scoped runners for lg2m (a personal account, so GitHub only
# allows per-repository runners; organizations get one org-wide runner, see
# ./waypoint-runner.nix).
#
# lg2m repos are public. Before adding one here, set the repo's
# Settings → Actions → General → "Require approval for all external
# contributors", or a fork PR can run code on mimir.
{
  lib,
  pkgs,
  config,
  ...
}:
let
  # Repositories under github.com/lg2m that get a runner on mimir.
  lg2mRepos = [ ];

  tokenKey = "github-runner/lg2m";
  unitName = repo: "lg2m-${repo}";
in
{
  assertions = [
    {
      assertion = lg2mRepos == [ ] || config.my.secrets.enable;
      message = "lg2m runners read their token from sops (${tokenKey}); enroll mimir first.";
    }
  ];

  sops.secrets = lib.mkIf (lg2mRepos != [ ]) {
    ${tokenKey}.restartUnits = map (r: "github-runner-${unitName r}.service") lg2mRepos;
  };

  services.github-runners = lib.listToAttrs (
    map (
      repo:
      lib.nameValuePair (unitName repo) {
        enable = true;
        name = "mimir-lg2m-${repo}";
        url = "https://github.com/lg2m/${repo}";
        tokenFile = config.sops.secrets.${tokenKey}.path;
        tokenType = "auto";
        replace = true;
        extraLabels = [
          "mimir"
          "nixos"
          "lg2m"
        ];
        extraPackages = with pkgs; [
          curl
          jq
        ];
        serviceOverrides = {
          Slice = "github-runners.slice";
          CPUQuota = "400%";
          MemoryMax = "4G";
        };
      }
    ) lg2mRepos
  );

  systemd.slices.github-runners = {
    description = "GitHub Actions runner fleet";
    sliceConfig = {
      CPUQuota = "800%";
      CPUWeight = 50;
      MemoryHigh = "16G";
      MemoryMax = "20G";
      MemorySwapMax = "2G";
    };
  };
}
