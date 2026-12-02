# sops-nix on nix-darwin: the shared `my.secrets` interface lives in
# modules/common/secrets.nix. Requires Remote Login (sshd) to have generated
# /etc/ssh/ssh_host_ed25519_key.
{ inputs, ... }:
{
  imports = [ inputs.sops-nix.darwinModules.sops ];
}
