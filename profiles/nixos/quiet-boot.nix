# Silent, animated boot: Plymouth splash in the initrd, no kernel/console spam,
# no blinking cursor.
{ lib, pkgs, ... }:
{
  boot = {
    plymouth = {
      enable = lib.mkDefault true;
      theme = lib.mkDefault "rings";
      themePackages = lib.mkDefault [
        (pkgs.adi1090x-plymouth-themes.override { selected_themes = [ "rings" ]; })
      ];
    };

    kernelParams = [
      "quiet"
      "splash"
      "vt.global_cursor_default=0"
      "console=/dev/null"
      "rd.udev.log_level=3"
      "udev.log_priority=3"
    ];
    consoleLogLevel = lib.mkDefault 3;
    # Upstream sets this from consoleLogLevel at mkDefault; override plainly.
    kernel.sysctl."kernel.printk" = "0 0 0 0";
  };
}
