{
  config,
  ...
}:
let
  key = "wireguard/dbs2/private_key";
  endpoint = "wireguard/dbs2/endpoint";
  iface = "dbs2";

  resolvectl = "${config.systemd.package}/bin/resolvectl";
in
{
  sops.secrets.${key} = { };
  sops.secrets.${endpoint} = { };

  sops.templates."${iface}.conf".content = ''
    [Interface]
    PrivateKey = ${config.sops.placeholder.${key}}
    Address = 192.168.10.19/32
    PostUp = ${resolvectl} dns %i 10.3.0.1
    PostUp = ${resolvectl} domain %i ~dbs.preprod
    PreDown = ${resolvectl} revert %i

    [Peer]
    PublicKey = 6XBTqvLFxOIB99AbrIjdCHXvaKzOsgKRBi0eauvK0Rk=
    AllowedIPs = 10.3.0.0/16,10.4.0.0/16,192.168.10.0/24,10.2.1.1/32
    Endpoint = ${config.sops.placeholder.${endpoint}}
    PersistentKeepalive = 25
  '';

  networking.wg-quick.interfaces.${iface} = {
    configFile = config.sops.templates."${iface}.conf".path;
    autostart = false;
  };
}
