{
  lib,
  config,
  host,
  hostName,
  inventory,
  ...
}:
let
  cfg = config.my.ssh;
  home = config.home.homeDirectory;

  # Machines this one may SSH into: those listing us in `sshFrom` (ADR 0002).
  targets = lib.filterAttrs (
    name: h: name != hostName && lib.elem hostName (h.sshFrom or [ ])
  ) inventory;
in
{
  options.my.ssh = {
    enable = lib.mkEnableOption "SSH client configuration";
  };

  config = lib.mkIf cfg.enable {
    home.file.".ssh/config".force = true;

    programs.ssh = {
      enable = true;
      enableDefaultConfig = false;
      includes = [
        "${home}/.ssh/config.private"
        "${home}/.ssh/hosts.d/*.conf"
      ];
      settings = {
        "*" = {
          AddKeysToAgent = "yes";
          ControlMaster = "auto";
          ControlPath = "${home}/.ssh/cm-%C";
          ControlPersist = "10m";
          ForwardAgent = false;
          HashKnownHosts = true;
          ServerAliveCountMax = 3;
          ServerAliveInterval = 60;
        };
        "github.com" = {
          HostName = "github.com";
          User = "git";
          IdentityFile = [ "${home}/.ssh/github_ed25519" ];
        };
        "gitlab.com" = {
          HostName = "gitlab.com";
          User = "git";
          IdentityFile = [ "${home}/.ssh/gitlab_ed25519" ];
        };
      }
      # Also match the MagicDNS name (`mimir.<tailnet>.ts.net`), which tailnet
      # discovery such as Rex Rune's "Add host" saves instead of the short name.
      // lib.mapAttrs' (
        name: h:
        lib.nameValuePair "${name} ${name}.*.ts.net" {
          HostName = "%h"; # resolved by tailscale MagicDNS
          User = h.user;
          ForwardAgent = false;
          IdentitiesOnly = true;
          IdentityFile = [ "${home}/.ssh/${host.userKeyFile}" ];
        }
      ) targets;
    };
  };
}
