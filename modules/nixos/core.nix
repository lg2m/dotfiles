# Core NixOS settings every machine gets via profiles/nixos/base.nix:
# nix maintenance (optimise, nh clean), firewall baseline.
# Locale, time zone and keymap are choices, so they live in the profile.
{
  lib,
  config,
  ...
}:
let
  cfg = config.my.core;
in
{
  options.my.core = {
    enable = lib.mkEnableOption "core NixOS settings (nix maintenance, firewall)";

    username = lib.mkOption {
      type = lib.types.str;
      example = "zmeyer";
      description = "Primary user of this machine (set by users/<name>/nixos.nix).";
    };
  };

  config = lib.mkIf cfg.enable {
    my.nix.trustedUser = cfg.username;

    nix.optimise = {
      automatic = true;
      dates = [ "05:00" ];
    };

    # Garbage collection via nh (replaces nix.gc).
    programs.nh = {
      enable = true;
      clean = {
        enable = true;
        dates = "weekly";
        extraArgs = "--keep-since 7d --keep 5";
      };
    };

    networking.firewall = {
      enable = true;
      # NOTE: extraInputRules only takes effect with networking.nftables.enable.
      # These hosts use the iptables backend, so this is currently inert.
      # Decide deliberately before switching to trustedInterfaces = [ "tailscale0" ]
      # (that would open every port to the tailnet). Tracked in docs/plans/progress.md.
      extraInputRules = ''
        -A INPUT -i tailscale0 -j ACCEPT
      '';
    };
  };
}
