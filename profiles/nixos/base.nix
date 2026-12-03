# Baseline for every NixOS machine (servers included).
{
  lib,
  pkgs,
  ...
}:
{
  my = {
    core.enable = lib.mkDefault true;
    nix.enable = lib.mkDefault true;
    networkmanager.enable = lib.mkDefault true;
    systemd-boot.enable = lib.mkDefault true;
  };

  boot = {
    kernelPackages = lib.mkDefault pkgs.linuxPackages_latest;
    kernel.sysctl = {
      # CAKE reduces bufferbloat and latency.
      "net.core.default_qdisc" = lib.mkDefault "cake";
      # BBR: better throughput and lower latency.
      "net.ipv4.tcp_congestion_control" = lib.mkDefault "bbr";
    };
  };

  environment.systemPackages = with pkgs; [
    git
    curl
    wget
    vim
  ];

  security = {
    polkit.enable = lib.mkDefault true;
    sudo.enable = lib.mkDefault false;
    sudo-rs.enable = lib.mkDefault true;
  };

  # systemd keeps core dumps up to 10% of the disk.
  systemd.coredump.settings.Coredump.MaxUse = lib.mkDefault "1G";

  time.timeZone = lib.mkDefault "America/Los_Angeles";
  console.keyMap = lib.mkDefault "us";
  services.xserver.xkb = {
    layout = lib.mkDefault "us";
    variant = lib.mkDefault "";
  };
  i18n = {
    defaultLocale = lib.mkDefault "en_US.UTF-8";
    extraLocaleSettings = lib.genAttrs [
      "LC_ADDRESS"
      "LC_IDENTIFICATION"
      "LC_MEASUREMENT"
      "LC_MONETARY"
      "LC_NAME"
      "LC_NUMERIC"
      "LC_PAPER"
      "LC_TELEPHONE"
      "LC_TIME"
    ] (_: lib.mkDefault "en_US.UTF-8");
  };

  services = {
    # Firmware updates: `fwupdmgr refresh && fwupdmgr update`.
    fwupd.enable = lib.mkDefault true;
    # Disk health. A failing SMART attribute raises a desktop notification
    # (mako) on workstations and a wall message everywhere.
    smartd = {
      enable = lib.mkDefault true;
      notifications.systembus-notify.enable = lib.mkDefault true;
    };
    openssh = {
      enable = lib.mkDefault true;
      settings = {
        KbdInteractiveAuthentication = lib.mkDefault false;
        PasswordAuthentication = lib.mkDefault false;
        PermitRootLogin = lib.mkDefault "no";
      };
    };
    tailscale = {
      enable = lib.mkDefault true;
      extraSetFlags = lib.mkDefault [ "--accept-dns" ];
    };
  };

  programs.ssh.startAgent = lib.mkDefault true;
}
