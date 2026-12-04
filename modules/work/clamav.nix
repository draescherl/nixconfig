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
        pkgs.jq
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
    # jq escapes the values: the file name is chosen by whoever sent the file.
    payload="$(
      jq --null-input --compact-output \
        --arg virus "$CLAM_VIRUSEVENT_VIRUSNAME" \
        --arg file "$CLAM_VIRUSEVENT_FILENAME" \
        --arg user "$user" \
        --arg host "$fqdn" \
        '{virus: $virus, file: $file, user: $user, host: $host}'
    )"
    curl "$notify_url" --json "$payload"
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
  # The VirusEvent script runs inside clamd's sandbox and needs the network.
  systemd.services.clamav-daemon.serviceConfig.PrivateNetwork = pkgs.lib.mkForce "no";
  systemd.services.clamav-clamonacc = {
    enable = true;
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
