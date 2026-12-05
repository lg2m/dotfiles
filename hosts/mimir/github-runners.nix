# GitHub Actions runners on mimir (ADR 0013). Every scope gets the same two
# persistent runners, small and large, labelled `mimir-small` / `mimir-large`.
# A scope is an organization URL, or one repository for lg2m: a personal
# account can't have account-wide runners.
#
# lg2m repos are public. Before adding one, set the repo's Settings → Actions →
# General → "Require approval for all external contributors", or a fork PR can
# run code on mimir.
#
# Kept free of my.* options so tests/github-runner-workspace.nix can import it.
{
  lib,
  pkgs,
  config,
  ...
}:
let
  # Repositories under github.com/lg2m that get runners on mimir.
  lg2mRepos = [ ];

  # <scope> = { url; token = sops key github-runner/<token>; }
  scopes = {
    waypoint = {
      url = "https://github.com/Waypoint-Interactive";
      token = "waypoint";
    };
    major-engineering = {
      url = "https://github.com/major-engineering";
      token = "major-engineering";
    };
  }
  // lib.genAttrs' lg2mRepos (
    repo:
    lib.nameValuePair "lg2m-${repo}" {
      url = "https://github.com/lg2m/${repo}";
      token = "lg2m";
    }
  );

  sizes = {
    small = {
      cpus = 4;
      memory = "8G";
    };
    large = {
      cpus = 8;
      memory = "12G";
    };
  };

  # <scope>-<size> → everything one runner needs.
  runners = lib.concatMapAttrs (
    scope: s:
    lib.mapAttrs' (
      size: limits:
      lib.nameValuePair "${scope}-${size}" (
        s
        // limits
        // {
          inherit size;
          # One user per token and size; lg2m repositories share theirs.
          user = "ci-${s.token}-${size}";
        }
      )
    ) sizes
  ) scopes;

  users = lib.unique (lib.mapAttrsToList (_: r: r.user) runners);
  tokens = lib.unique (lib.mapAttrsToList (_: r: r.token) runners);
  tokenKey = token: "github-runner/${token}";

  mkRunner = unit: r: {
    enable = true;
    # GitHub names only need to be unique per scope; the unit name (local to
    # mimir) carries the scope.
    name = "mimir-${r.size}";
    inherit (r) url user;
    group = r.user;
    tokenFile = config.sops.secrets.${tokenKey r.token}.path;
    tokenType = "auto";
    ephemeral = false;
    # Any config change makes the module wipe local state and re-register;
    # replace lets the new registration take over the existing runner name.
    replace = true;
    # Outside the registration state (/var/lib/github-runner/<unit>), which the
    # module clears on re-registration.
    workDir = "/var/lib/github-runner-work/${unit}";
    extraEnvironment.IDLE_CI_STATE_DIR = "/var/lib/github-runner-ci-state/${unit}";
    extraLabels = [
      "mimir"
      "nixos"
      "mimir-${r.size}"
    ];
    extraPackages = with pkgs; [
      curl
      jq
      docker
      which
      util-linux
      nodejs_24
    ];
    serviceOverrides = {
      # Create the workspace before namespace setup, outside credential state.
      StateDirectory = [
        "github-runner-work/${unit}"
        "github-runner-ci-state/${unit}"
      ];
      Slice = "github-runners.slice";
      CPUQuota = "${toString (r.cpus * 100)}%";
      MemoryMax = r.memory;
      MemorySwapMax = "1G";
      # Nix and Docker need writable, host-visible temporary paths.
      PrivateUsers = false;
      PrivateTmp = false;
      ReadWritePaths = [
        "/tmp"
        "/var/tmp"
      ];
      # mkForce: upstream github-runner sets Restart = "no" for non-ephemeral
      # runners; these are persistent, so restart them on failure instead.
      Restart = lib.mkForce "on-failure";
      RestartSec = 10;
    };
  };
in
{
  assertions = map (u: {
    assertion = lib.stringLength u <= 32;
    message = "github runner user ${u} is longer than 32 characters; shorten its token name.";
  }) users;

  users.groups = lib.genAttrs users (_: { });
  users.users = lib.genAttrs users (user: {
    isSystemUser = true;
    group = user;
    extraGroups = [ "docker" ];
  });

  sops.secrets = lib.genAttrs' tokens (
    token:
    lib.nameValuePair (tokenKey token) {
      restartUnits = lib.mapAttrsToList (unit: _: "github-runner-${unit}.service") (
        lib.filterAttrs (_: r: r.token == token) runners
      );
    }
  );

  services.github-runners = lib.mapAttrs mkRunner runners;

  # The whole fleet shares these limits, whatever each runner allows: mimir
  # has 16 threads and 28 GiB, and the desktop and opencode keep the rest.
  systemd.slices.github-runners = {
    description = "GitHub Actions runner fleet";
    sliceConfig = {
      CPUQuota = "1200%";
      CPUWeight = 50;
      MemoryHigh = "18G";
      MemoryMax = "22G";
      MemorySwapMax = "2G";
    };
  };
}
