# Compressed swap in RAM (zram). Gives the kernel somewhere to page out cold
# anon/tmpfs memory before the OOM killer fires, without needing a disk swap.
{ lib, config, ... }:
let
  cfg = config.my.zram;
in
{
  options.my.zram = {
    enable = lib.mkEnableOption "zram compressed swap";

    memoryPercent = lib.mkOption {
      type = lib.types.ints.between 1 200;
      default = 50;
      description = "Maximum uncompressed size of the zram device, as a percentage of RAM.";
    };

    algorithm = lib.mkOption {
      type = lib.types.str;
      default = "zstd";
      description = "Compression algorithm for the zram device.";
    };
  };

  config = lib.mkIf cfg.enable {
    zramSwap = {
      enable = true;
      inherit (cfg) memoryPercent algorithm;
      # Above any disk swap so cold pages land in zram first.
      priority = 100;
    };

    # zram swap-in is cheap (no disk I/O), so prefer swapping over dropping
    # page cache, and don't read ahead neighbouring pages.
    # https://wiki.archlinux.org/title/Zram#Optimizing_swap_on_zram
    boot.kernel.sysctl = {
      "vm.swappiness" = 180;
      "vm.page-cluster" = 0;
    };
  };
}
