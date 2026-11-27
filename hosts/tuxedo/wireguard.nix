{ config, ... }:
let
  key = "wireguard/home/private_key";
  endpoint = "wireguard/home/endpoint";
  iface = "home";
in
{
  imports = [ ../../modules/sops.nix ];

  sops.secrets.${key} = { };
  sops.secrets.${endpoint} = { };

  sops.templates."${iface}.conf".content = ''
    [Interface]
    PrivateKey = ${config.sops.placeholder.${key}}
    Address = 192.168.5.6/32,fd31:9f21:6d9e:ac36:0:0:0:3/128
    DNS = 192.168.5.1,fd31:9f21:6d9e:ac36:0:0:0:1

    [Peer]
    PublicKey = urK3Gy3s92PFmPz8Tohy1KcOk+1n0CrIa45vhefl+mE=
    AllowedIPs = 0.0.0.0/0,::/0,192.168.1.0/24
    Endpoint = ${config.sops.placeholder.${endpoint}}
  '';

  networking.wg-quick.interfaces.${iface} = {
    autostart = false;
    configFile = config.sops.templates."${iface}.conf".path;
  };
}
