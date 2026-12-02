# sops-nix on NixOS: the shared `my.secrets` interface (modules/common/secrets.nix)
# plus the NixOS-only login password.
{
  lib,
  config,
  inputs,
  ...
}:
let
  cfg = config.my.secrets;
  user = config.my.core.username;
  home = config.users.users.${user}.home;
in
{
  imports = [ inputs.sops-nix.nixosModules.sops ];

  options.my.secrets.userPassword = lib.mkOption {
    type = lib.types.bool;
    default = false;
    description = ''
      Set the primary user's password from `users/<name>/password` (a
      crypt(3) hash, e.g. `mkpasswd -m yescrypt`). Leave users.mutableUsers
      at its default (true) until a login with it has been verified.
    '';
  };

  # ~/.ssh must exist (and be private) before sops-nix links keys into it.
  config = lib.mkIf (cfg.enable && cfg.sshKeys != [ ]) {
    systemd.tmpfiles.rules = [ "d ${home}/.ssh 0700 ${user} users -" ];
  };
}
