{
  config,
  lib,
  pkgs,
  ...
}:
let
  key = "wireguard/home/private_key";
  endpoint = "wireguard/home/endpoint";
  iface = "home";

  ip = "${pkgs.iproute2}/bin/ip";
  resolvectl = "${config.systemd.package}/bin/resolvectl";
in
{
  imports = [ ../../modules/sops.nix ];

  sops.secrets.${key} = { };
  sops.secrets.${endpoint} = { };

  # Needed for the per-tunnel DNS settings.
  services.resolved.enable = true;

  sops.templates."${iface}.conf" = {
    restartUnits = [ "wg-quick-${iface}.service" ];
    content = ''
      [Interface]
      PrivateKey = ${config.sops.placeholder.${key}}
      Address = 192.168.5.6/32,fd31:9f21:6d9e:ac36:0:0:0:3/128
      # Same mark as the work tunnel, so this tunnel's packets do not go through it.
      FwMark = 51820
      # Routes are added by hand: wg-quick cannot set a metric.
      Table = off
      PostUp = ${ip} route add 192.168.5.0/24 dev %i
      PostUp = ${ip} -6 route add fd31:9f21:6d9e:ac36::/64 dev %i
      # Higher metric than a directly connected network, so the LAN is reached directly at home.
      PostUp = ${ip} route add 192.168.1.0/24 dev %i metric 1000
      PostUp = ${resolvectl} dns %i 192.168.5.1 fd31:9f21:6d9e:ac36::1
      PostUp = ${resolvectl} domain %i ~.
      PreDown = ${resolvectl} revert %i

      [Peer]
      PublicKey = urK3Gy3s92PFmPz8Tohy1KcOk+1n0CrIa45vhefl+mE=
      AllowedIPs = 192.168.5.0/24,192.168.1.0/24,fd31:9f21:6d9e:ac36::/64
      Endpoint = ${config.sops.placeholder.${endpoint}}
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
}
