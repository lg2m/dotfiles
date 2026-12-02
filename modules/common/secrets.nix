# The system-level `my.secrets` interface, shared by NixOS and nix-darwin
# (ADR 0006). Hosts say *what* they need; this module knows *where* it
# lives:
#
#   my.secrets.sshKeys = [ "github" "codeberg" ];   # -> ~/.ssh/<name>_ed25519
#   sops.secrets."myservice/api-key" = { };         # plain sops-nix for the rest
#
# Secrets come from secrets/hosts/<hostName>.yaml, encrypted to the admin key
# and this host's SSH host key, and are decrypted with
# /etc/ssh/ssh_host_ed25519_key. The platform modules (modules/{nixos,darwin}/
# secrets.nix) import the matching sops-nix module and add platform extras.
{
  lib,
  config,
  hostName,
  ...
}:
let
  cfg = config.my.secrets;
  user = config.my.core.username;
  home = config.users.users.${user}.home;
  hostFile = ../../secrets/hosts + "/${hostName}.yaml";
in
{
  options.my.secrets = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = builtins.pathExists hostFile;
      defaultText = lib.literalExpression "builtins.pathExists secrets/hosts/<host>.yaml";
      description = ''
        Use sops-nix with secrets/hosts/<host>.yaml as the default file.
        On by default once that file exists, so a host builds and works
        before it has been enrolled.
      '';
    };

    sshKeys = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [
        "github"
        "codeberg"
      ];
      description = ''
        SSH private keys to install as ~/.ssh/<name>_ed25519 for the primary
        user. Each is read from `ssh/<name>` in the host secrets file.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    sops = {
      defaultSopsFile = hostFile;
      age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
      # Only the SSH host key is used; don't also look for GPG keys.
      gnupg.sshKeyPaths = [ ];

      secrets = lib.listToAttrs (
        map (
          name:
          lib.nameValuePair "ssh/${name}" {
            owner = user;
            mode = "0600";
            path = "${home}/.ssh/${name}_ed25519";
          }
        ) cfg.sshKeys
      );
    };
  };
}
