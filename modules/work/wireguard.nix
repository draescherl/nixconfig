{
  config,
  lib,
  pkgs,
  ...
}:
let
  key = "wireguard/work/private_key";
  endpoint = "wireguard/work/endpoint";
  iface = "work";

  dbs2Key = "wireguard/dbs2/private_key";
  dbs2Endpoint = "wireguard/dbs2/endpoint";
  dbs2Iface = "dbs2";

  ip = "${pkgs.iproute2}/bin/ip";
  resolvectl = "${config.systemd.package}/bin/resolvectl";
in
{
  imports = [ ../sops.nix ];

  sops.secrets.${key} = { };
  sops.secrets.${endpoint} = { };

  sops.templates."${iface}.conf" = {
    restartUnits = [ "wg-quick-${iface}.service" ];
    content = ''
      [Interface]
      PrivateKey = ${config.sops.placeholder.${key}}
      Address = 10.0.60.12
      # Pinned: the home tunnel carries the same mark to stay out of this tunnel.
      FwMark = 51820
      # The tunnel is IPv4 only: refuse IPv6 beyond local networks so it cannot bypass the tunnel.
      PostUp = ${ip} -6 route replace unreachable default table 51820
      PostUp = ${ip} -6 rule add not fwmark 51820 table 51820
      PostUp = ${ip} -6 rule add table main suppress_prefixlength 0
      PreDown = ${ip} -6 rule del table main suppress_prefixlength 0 || true
      PreDown = ${ip} -6 rule del not fwmark 51820 table 51820 || true
      PreDown = ${ip} -6 route del unreachable default table 51820 || true

      [Peer]
      PublicKey = 2Tur8/Ff09w7Sdx7lwT1rzkbWwgvC8MYeK5unq4ywxU=
      AllowedIPs = 0.0.0.0/0
      Endpoint = ${config.sops.placeholder.${endpoint}}
      PersistentKeepalive = 300
    '';
  };

  networking.wg-quick.interfaces.${iface}.configFile = config.sops.templates."${iface}.conf".path;

  systemd.services."wg-quick-${iface}" = {
    # Started once the clock is synchronized: with a wrong clock the tunnel
    # cannot connect, and it then blocks the traffic needed to synchronize.
    # Not tied to multi-user.target, so an offline boot still completes.
    after = [ "clock-synced.service" ];
    wantedBy = lib.mkForce [ "clock-synced.service" ];
    # The network is often not up yet when the tunnel starts at boot.
    serviceConfig = {
      Restart = "on-failure";
      RestartSec = 30;
    };
  };

  sops.secrets.${dbs2Key} = { };
  sops.secrets.${dbs2Endpoint} = { };

  # Needed for the per-tunnel DNS settings.
  services.resolved.enable = true;

  sops.templates."${dbs2Iface}.conf".content = ''
    [Interface]
    PrivateKey = ${config.sops.placeholder.${dbs2Key}}
    Address = 192.168.10.19/32
    PostUp = ${resolvectl} dns %i 10.3.0.1
    PostUp = ${resolvectl} domain %i ~dbs.preprod
    PreDown = ${resolvectl} revert %i

    [Peer]
    PublicKey = 6XBTqvLFxOIB99AbrIjdCHXvaKzOsgKRBi0eauvK0Rk=
    AllowedIPs = 10.3.0.0/16,10.4.0.0/16,192.168.10.0/24,10.2.1.1/32
    Endpoint = ${config.sops.placeholder.${dbs2Endpoint}}
    PersistentKeepalive = 25
  '';

  networking.wg-quick.interfaces.${dbs2Iface} = {
    configFile = config.sops.templates."${dbs2Iface}.conf".path;
    # Started by hand: it cannot be up at the same time as the dbs1 access.
    autostart = false;
  };
}
