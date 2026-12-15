# System76 Pangolin (pang14), from the installed hardware-configuration.nix.
{
  config,
  lib,
  modulesPath,
  ...
}:
{
  imports = [ (modulesPath + "/installer/scan/not-detected.nix") ];
  boot.initrd.availableKernelModules = [
    "nvme"
    "xhci_pci"
    "usb_storage"
    "sd_mod"
  ];
  boot.kernelModules = [ "kvm-amd" ];
  boot.initrd.luks.devices."luks-ca049273-cee4-4617-9373-5df4b83a0f9a".device =
    "/dev/disk/by-uuid/ca049273-cee4-4617-9373-5df4b83a0f9a";
  fileSystems."/" = {
    device = "/dev/mapper/luks-ca049273-cee4-4617-9373-5df4b83a0f9a";
    fsType = "ext4";
  };
  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/AD93-6BA5";
    fsType = "vfat";
    options = [
      "fmask=0077"
      "dmask=0077"
    ];
  };
  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
}
