{
  config,
  pkgs,
  username,
  ...
}:
let
  key = "wireguard/work/private_key";
  endpoint = "wireguard/work/endpoint";
  iface = "work";
  ip = "${pkgs.iproute2}/bin/ip";

  dbs2Key = "wireguard/dbs2/private_key";
  dbs2Endpoint = "wireguard/dbs2/endpoint";
  dbs2Iface = "dbs2";
  resolvectl = "${config.systemd.package}/bin/resolvectl";

  notifyUrl = "clamav/notify_url";
  notifyPath = "/usr/sbin/clamav-notify-cc.sh";
  quarantineDir = "/var/lib/clamav/quarantine";

  fleetHostname = "osquery/tls_hostname";
  fleetCert = "osquery/fleet_pem";
  fleetEnrollSecret = "osquery/enroll_secret";
  # clamd runs VirusEvent with an empty environment, so the script sets its own PATH.
  notifyScript = pkgs.writeShellScript "clamav-notify-cc.sh" ''
    export PATH=${
      pkgs.lib.makeBinPath [
        pkgs.coreutils
        pkgs.hostname
        pkgs.curl
      ]
    }

    notify_url="$(cat ${config.sops.secrets.${notifyUrl}.path})"

    if [[ -z "$CLAM_VIRUSEVENT_FILENAME" || -z "$CLAM_VIRUSEVENT_VIRUSNAME" ]]; then
      echo "Unexpected input"
      exit 1
    fi

    user="$(whoami)"
    fqdn="$(hostname -f)"
    echo "Virus detection notification sent at: $(date)"
    curl "$notify_url" --json "{\"virus\":\"$CLAM_VIRUSEVENT_VIRUSNAME\",\"file\":\"$CLAM_VIRUSEVENT_FILENAME\",\"user\":\"$user\",\"host\":\"$fqdn\"}"
  '';
in
{
  imports = [ ./sops.nix ];

  environment.systemPackages = with pkgs; [
    clever-tools
    glab
    slack
  ];

  programs._1password.enable = true;
  programs._1password-gui.enable = true;
  programs._1password-gui.polkitPolicyOwners = [ username ];
  environment.etc = {
    "1password/custom_allowed_browsers" = {
      text = ''
        zen
      '';
      mode = "0755";
    };
  };

  services.clamav.daemon.enable = true;
  services.clamav.daemon.settings = {
    OnAccessExcludeUname = "clamav";
    OnAccessIncludePath = "/home/${username}/Downloads";
    VirusEvent = notifyPath;
  };
  sops.secrets.${notifyUrl}.owner = "clamav";
  systemd.tmpfiles.rules = [
    "L+ ${notifyPath} - - - - ${notifyScript}"
    "d ${quarantineDir} 0755 root root -"
  ];
  services.clamav.updater.enable = true;
  systemd.services.clamav-freshclam.wants = [ "network-online.target" ];
  systemd.services.clamav-daemon = {
    path = [
      pkgs.bash
      pkgs.nix
      pkgs.coreutils-full
      pkgs.hostname
      pkgs.curl
    ];
    serviceConfig = pkgs.lib.mkForce {
      ExecStart = "${pkgs.clamav}/bin/clamd";
      ExecReload = "${pkgs.coreutils}/bin/kill -USR2 $MAINPID";
      User = "clamav";
      Group = "clamav";
      StateDirectory = "clamav";
      RuntimeDirectory = "clamav";
      PrivateNetwork = "no";
    };
  };
  systemd.services.clamav-clamonacc = {
    enable = true;
    path = [
      pkgs.nix
      pkgs.bash
    ];
    unitConfig = {
      Description = "ClamAV daemon for on-access scanning";
      Wants = "network-online.target";
      After = "network-online.target syslog.target";
      Requires = "clamav-daemon.service";
    };
    serviceConfig = {
      Type = "simple";
      ExecStartPre = "${pkgs.bash}/bin/bash -c \"while [ ! -S /run/clamav/clamd.ctl ]; do sleep 1; done\"";
      ExecStart = "${pkgs.clamav}/bin/clamonacc --foreground --stream --move=${quarantineDir}";
      Restart = "on-failure";
    };
    wantedBy = [ "multi-user.target" ];
  };

  sops.secrets.${fleetHostname} = { };
  sops.secrets.${fleetCert} = { };
  sops.secrets.${fleetEnrollSecret} = { };

  sops.templates."osquery.flags" = {
    restartUnits = [ "osqueryd.service" ];
    content = ''
      # Server
      --tls_hostname=${config.sops.placeholder.${fleetHostname}}
      --tls_server_certs=${config.sops.secrets.${fleetCert}.path}
      # Enrollment
      --host_identifier=instance
      --enroll_secret_path=${config.sops.secrets.${fleetEnrollSecret}.path}
      --enroll_tls_endpoint=/api/osquery/enroll
      # Configuration
      --config_plugin=tls
      --config_tls_endpoint=/api/v1/osquery/config
      --config_refresh=10
      # Live query
      --disable_distributed=false
      --distributed_plugin=tls
      --distributed_interval=10
      --distributed_tls_max_attempts=3
      --distributed_tls_read_endpoint=/api/v1/osquery/distributed/read
      --distributed_tls_write_endpoint=/api/v1/osquery/distributed/write
      --enable_tables=chrome_extensions,cpu_info,cpuid,disk_encryption,firefox_addons,kernel_info,os_version,osquery_extensions,osquery_flags,osquery_info,osquery_packs,osquery_registry,osquery_schedule,processes,system_info,time,uptime,mounts,iptables,systemd_units
      # Logging
      --logger_plugin=tls
      --logger_tls_endpoint=/api/v1/osquery/log
      --logger_tls_period=10
      # Verbose option to have a look at queries
      --verbose
    '';
  };

  services.osquery = {
    enable = true;
    flags = {
      flagfile = config.sops.templates."osquery.flags".path;
    };
  };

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

  # The network is often not up yet when the tunnel starts at boot.
  systemd.services."wg-quick-${iface}".serviceConfig = {
    Restart = "on-failure";
    RestartSec = 30;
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
