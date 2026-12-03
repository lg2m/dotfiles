# Baseline for every NixOS machine (servers included).
{
  lib,
  pkgs,
  ...
}:
{
  my = {
    core.enable = lib.mkDefault true;
    dbus.enable = lib.mkDefault true;
    nix.enable = lib.mkDefault true;
    networkmanager.enable = lib.mkDefault true;
    sudo-rs.enable = lib.mkDefault true;
    systemd-boot.enable = lib.mkDefault true;
    tailscale = {
      enable = lib.mkDefault true;
      extraSetFlags = lib.mkDefault [ "--accept-dns" ];
    };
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

  security.polkit.enable = lib.mkDefault true;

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

  services.openssh = {
    enable = lib.mkDefault true;
    settings = {
      KbdInteractiveAuthentication = lib.mkDefault false;
      PasswordAuthentication = lib.mkDefault false;
      PermitRootLogin = lib.mkDefault "no";
    };
  };

  programs.ssh.startAgent = lib.mkDefault true;
}
