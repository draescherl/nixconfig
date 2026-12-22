{
  config,
  pkgs,
  ...
}:
let
  key = "wireguard/home/private_key";
  endpoint = "wireguard/home/endpoint";
  iface = "home";

  ip = "${pkgs.iproute2}/bin/ip";
in
{
  sops.secrets.${key} = { };
  sops.secrets.${endpoint} = { };

  sops.templates."${iface}.conf".content = ''
    [Interface]
    PrivateKey = ${config.sops.placeholder.${key}}
    Address = 192.168.5.6/32
    DNS = 192.168.5.1
    # Pinned: the IPv6 rules below rely on it.
    FwMark = 51820
    # The tunnel is IPv4 only: refuse IPv6 beyond local networks so it cannot
    # bypass the tunnel.
    PostUp = ${ip} -6 route replace unreachable default table 51820
    PostUp = ${ip} -6 rule add not fwmark 51820 table 51820
    PostUp = ${ip} -6 rule add table main suppress_prefixlength 0
    PreDown = ${ip} -6 rule del table main suppress_prefixlength 0 || true
    PreDown = ${ip} -6 rule del not fwmark 51820 table 51820 || true
    PreDown = ${ip} -6 route del unreachable default table 51820 || true

    [Peer]
    PublicKey = urK3Gy3s92PFmPz8Tohy1KcOk+1n0CrIa45vhefl+mE=
    # The home LAN is listed on its own: a default route alone loses against a
    # local network using the same range.
    AllowedIPs = 0.0.0.0/0,192.168.1.0/24
    Endpoint = ${config.sops.placeholder.${endpoint}}
  '';

  networking.wg-quick.interfaces.${iface} = {
    configFile = config.sops.templates."${iface}.conf".path;
    autostart = false;
  };
}
