# Self-hosted GitHub Actions runners for github.com/veyr-lang.
# The token comes from ./runner-tokens.nix.
{ lib, pkgs, ... }:
let
  runnerCount = 3;
  runnerNames = map (index: if index == 1 then "mimir" else "mimir-${toString index}") (
    lib.range 1 runnerCount
  );
in
{
  services.github-runners = lib.genAttrs runnerNames (name: {
    inherit name;
    enable = true;
    url = "https://github.com/veyr-lang";
    tokenType = "auto";
    replace = true;

    extraLabels = [
      "mimir"
      "nixos"
    ];

    extraPackages = with pkgs; [
      curl
      jq
    ];

    serviceOverrides.Slice = "github-runners.slice";
  });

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
