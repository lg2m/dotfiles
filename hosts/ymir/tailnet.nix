# Mullvad looks up non-default main routes before Tailscale's table 52.
{ pkgs, ... }:
let
  ipv4 = "100.64.0.0/10";
  ipv6 = "fd7a:115c:a1e0::/48";
  device = "sys-subsystem-net-devices-tailscale0.device";
  # Mullvad's documented split-tunnel connection mark admits the flow.
  # https://mullvad.net/en/help/split-tunneling-with-linux-advanced
  rules = pkgs.writeText "ymir-tailnet.nft" ''
    destroy table inet ymir_tailnet
    table inet ymir_tailnet {
      chain output {
        type filter hook output priority -10; policy accept;
        oifname "tailscale0" ip daddr ${ipv4} ct mark set 0x00000f41
        oifname "tailscale0" ip6 daddr ${ipv6} ct mark set 0x00000f41
      }
      chain input {
        type filter hook input priority -10; policy accept;
        iifname "tailscale0" ip saddr ${ipv4} ct mark set 0x00000f41
        iifname "tailscale0" ip6 saddr ${ipv6} ct mark set 0x00000f41
      }
    }
  '';
in
{
  systemd.services.ymir-tailnet = {
    description = "Keep tailnet peers and MagicDNS reachable through Tailscale with Mullvad";
    wantedBy = [
      device
      "multi-user.target"
    ];
    bindsTo = [ device ];
    after = [ device ];
    path = [
      pkgs.iproute2
      pkgs.nftables
    ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      nft -f ${rules}
      ip -4 route replace ${ipv4} dev tailscale0 metric 52000 table main
      ip -6 route replace ${ipv6} dev tailscale0 metric 52000 table main
    '';
    postStop = ''
      ip -4 route del ${ipv4} dev tailscale0 metric 52000 table main 2>/dev/null || true
      ip -6 route del ${ipv6} dev tailscale0 metric 52000 table main 2>/dev/null || true
      nft destroy table inet ymir_tailnet
    '';
  };
}
