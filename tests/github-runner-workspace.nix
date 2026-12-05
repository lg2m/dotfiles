# Real systemd namespace/startup regression; the GitHub API and sops are stubbed.
{
  pkgs ?
    let
      flake = builtins.getFlake (toString ../.);
    in
    import flake.inputs.nixpkgs { system = builtins.currentSystem; },
}:
let
  units = [
    "waypoint-small"
    "waypoint-large"
  ];
  common = { lib, pkgs, ... }: {
    imports = [ ../hosts/mimir/github-runners.nix ];
    # Stand-in for sops-nix: every token path points at a test file.
    options.sops.secrets = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.submodule {
          options = {
            path = lib.mkOption { default = "/etc/test-runner-token"; };
            restartUnits = lib.mkOption { default = [ ]; };
          };
        }
      );
    };
    config = {
      users.groups.docker = { };
      services.github-runners = lib.genAttrs units (_: {
        extraPackages = lib.mkForce [ ];
        package = pkgs.callPackage (
          _:
          pkgs.writeShellScriptBin "Runner.Listener" ''
            set -eu
            case "$1" in
              configure)
                temporary=$(mktemp)
                rm "$temporary"
                mkdir -p "$RUNNER_ROOT/_diag"
                touch "$RUNNER_ROOT/.runner" "$RUNNER_ROOT/.credentials" "$RUNNER_ROOT/.credentials_rsaparams"
                ;;
              run) exec ${pkgs.coreutils}/bin/sleep infinity ;;
              *) exit 1 ;;
            esac
          ''
        ) { };
      });
      systemd.tmpfiles.rules = [ "f /etc/test-runner-token 0600 root root - test-registration-token" ];
    };
  };
in
pkgs.testers.runNixOSTest {
  name = "github-runner-workspace";
  nodes = {
    fixed = common;
    readonly = { lib, ... }: {
      imports = [ common ];
      systemd.services.github-runner-waypoint-small.serviceConfig.ReadWritePaths = lib.mkForce [
        "/var/lib/github-runner-work/waypoint-small"
      ];
    };
    broken = { lib, ... }: {
      imports = [ common ];
      services.github-runners.waypoint-small.workDir = lib.mkForce "/var/lib/github-runner/waypoint-small/work";
      systemd.services.github-runner-waypoint-small.serviceConfig.StateDirectory = lib.mkForce [
        "github-runner/waypoint-small"
      ];
    };
  };
  testScript = ''
    start_all()
    broken.wait_until_succeeds("journalctl -u github-runner-waypoint-small.service --no-pager | grep 226/NAMESPACE")
    readonly.wait_until_succeeds("journalctl -u github-runner-waypoint-small.service --no-pager | grep 'Read-only file system'")
    fixed.wait_for_unit("github-runner-waypoint-small.service")
    fixed.wait_for_unit("github-runner-waypoint-large.service")
    fixed.succeed("runuser -u ci-waypoint-small -- touch /var/lib/github-runner-work/waypoint-small/owned")
    fixed.succeed("test -f /var/lib/github-runner/waypoint-small/.runner")
    fixed.succeed("runuser -u ci-waypoint-large -- touch /var/lib/github-runner-work/waypoint-large/owned")
    fixed.succeed("runuser -u ci-waypoint-small -- touch /var/lib/github-runner-ci-state/waypoint-small/receipt")
    fixed.succeed("runuser -u ci-waypoint-large -- touch /var/lib/github-runner-ci-state/waypoint-large/receipt")
    fixed.succeed("systemctl restart github-runner-waypoint-large.service")
    fixed.wait_for_unit("github-runner-waypoint-large.service")
    fixed.succeed("test -f /var/lib/github-runner-ci-state/waypoint-large/receipt")
    fixed.succeed("systemctl stop github-runner-waypoint-small.service")
    fixed.succeed("rm /var/lib/github-runner/waypoint-small/.nixos-current-config.json")
    fixed.succeed("systemctl start github-runner-waypoint-small.service")
    fixed.wait_for_unit("github-runner-waypoint-small.service")
    fixed.succeed("test -d /var/lib/github-runner-work/waypoint-small")
    fixed.succeed("test ! -e /var/lib/github-runner-work/waypoint-small/owned")
    fixed.succeed("test -f /var/lib/github-runner-ci-state/waypoint-small/receipt")
    fixed.succeed("test -f /var/lib/github-runner/waypoint-small/.runner")
  '';
}
