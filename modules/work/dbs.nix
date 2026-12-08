{
  config,
  lib,
  ...
}:
let
  key = "wireguard/dbs2/private_key";
  endpoint = "wireguard/dbs2/endpoint";
  iface = "dbs2";

  ca = ./certs/dbs-preprod.pem;

  resolvectl = "${config.systemd.package}/bin/resolvectl";
in
{
  sops.secrets.${key} = { };
  sops.secrets.${endpoint} = { };

  # Needed for the per-tunnel DNS settings.
  services.resolved.enable = true;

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
    # Started by hand: it cannot be up at the same time as the dbs1 access.
    autostart = false;
  };

  security.pki.certificateFiles = [ ca ];

  # Node.js ignores the system store.
  environment.variables.NODE_EXTRA_CA_CERTS = "/etc/ssl/certs/ca-certificates.crt";

  # Zen reads its policies from its own package, not from /etc. Applied after
  # the overlay which defines zen-browser.
  nixpkgs.overlays = lib.mkAfter [
    (final: prev: {
      zen-browser = prev.zen-browser.override {
        policies.Certificates.Install = [ "${ca}" ];
      };
    })
  ];
}
