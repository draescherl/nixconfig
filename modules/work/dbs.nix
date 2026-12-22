{
  lib,
  ...
}:
let
  ca = ./certs/dbs-preprod.pem;
in
{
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
