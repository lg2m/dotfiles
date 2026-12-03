# PLACEHOLDER: replace this file with the output of
#   nixos-generate-config --show-hardware-config
# (docs/runbook/add-host-nixos.md). It exists so that flake/checks.nix can
# evaluate the template as a host.
{ hostName, ... }:
{
  assertions = [
    {
      assertion = hostName == "template-nixos";
      message = "hosts/${hostName}/hardware.nix is still the template placeholder. Replace it with the output of `nixos-generate-config --show-hardware-config`.";
    }
  ];

  fileSystems."/" = {
    device = "/dev/disk/by-label/nixos";
    fsType = "ext4";
  };
}
