{
  config,
  pkgs,
  username,
  ...
}:
let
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
  imports = [ ../sops.nix ];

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
}
