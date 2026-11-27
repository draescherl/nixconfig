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

  notifyUrl = "clamav/notify_url";
  notifyPath = "/usr/sbin/clamav-notify-cc.sh";
  quarantineDir = "/var/lib/clamav/quarantine";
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

  services.osquery = {
    enable = true;
    flags = {
      flagfile = "/etc/osquery/osquery.flags";
    };
  };

  sops.secrets.${key} = { };
  sops.secrets.${endpoint} = { };

  sops.templates."${iface}.conf".content = ''
    [Interface]
    PrivateKey = ${config.sops.placeholder.${key}}
    Address = 10.0.60.12
    DNS = 1.1.1.1

    [Peer]
    PublicKey = 2Tur8/Ff09w7Sdx7lwT1rzkbWwgvC8MYeK5unq4ywxU=
    AllowedIPs = 0.0.0.0/0
    Endpoint = ${config.sops.placeholder.${endpoint}}
    PersistentKeepalive = 300
  '';

  networking.wg-quick.interfaces.${iface} = {
    autostart = false;
    configFile = config.sops.templates."${iface}.conf".path;
  };
}
