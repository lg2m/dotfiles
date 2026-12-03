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
        # --keep-one: never drop a project's last .direnv dev shell.
        extraArgs = "--keep-since 7d --keep 5 --keep-one";
      };
    };

    # No tailscale0 rule here: tailscaled (netfilter mode "on", the default)
    # inserts its own ts-input chain that accepts everything on tailscale0, so
    # tailnet access is governed by Tailscale ACLs. See docs/adr/0012-tailnet-firewall.md.
    networking.firewall.enable = true;
  };
}
