{ config, pkgs, ... }:
{
  # Keep the LUKS prompt and early boot errors visible on the laptop.
  disabledModules = [ ../../profiles/nixos/quiet-boot.nix ];
  my.systemd-boot.timeout = 5;
  my.secrets.sshKeys = [ "github" ];

  imports = [
    ../../users/zmeyer/nixos.nix
    ../../profiles/nixos/workstation.nix
    ../../profiles/nixos/docker.nix
    ../../profiles/desktop/hyprland/nixos.nix
    ./hardware.nix
    ./tailnet.nix
  ];

  hardware.enableRedistributableFirmware = true;
  hardware.graphics.enable = true;
  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;
  services.mullvad-vpn = {
    enable = true;
    gui.enable = true;
  };

  services.logind.settings.Login = {
    HandleLidSwitch = "suspend";
    HandleLidSwitchExternalPower = "suspend";
    HandleLidSwitchDocked = "ignore";
  };

  # Apply the current power source at startup and on charger changes.
  systemd.services.ymir-power-profile = {
    description = "Select the Pangolin power profile";
    wantedBy = [ "graphical.target" ];
    requires = [ "power-profiles-daemon.service" ];
    after = [ "power-profiles-daemon.service" ];
    serviceConfig.Type = "oneshot";
    path = [
      pkgs.power-profiles-daemon
      pkgs.systemd
    ];
    script = ''
      # The daemon rejects setting BatteryAware to its current value.
      aware=$(busctl get-property org.freedesktop.UPower.PowerProfiles \
        /org/freedesktop/UPower/PowerProfiles org.freedesktop.UPower.PowerProfiles BatteryAware)
      if [ "$aware" = 'b true' ]; then
        powerprofilesctl configure-battery-aware --disable
      fi
      read -r online < /sys/class/power_supply/ADP1/online
      profile=power-saver
      if [ "$online" = 1 ]; then
        profile=balanced
      fi
      if [ "$(powerprofilesctl get)" != "$profile" ]; then
        powerprofilesctl set "$profile"
      fi
    '';
  };
  services.udev.extraRules = ''
    ACTION=="change", SUBSYSTEM=="power_supply", KERNEL=="ADP1", RUN+="${pkgs.systemd}/bin/systemctl --no-block restart ymir-power-profile.service"
  '';

  services.openssh = {
    openFirewall = false;
    settings.AllowUsers = [ config.my.core.username ];
  };

  system.stateVersion = "26.11";
}
