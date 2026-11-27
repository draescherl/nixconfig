{ config, ... }:
let
  fleetHostname = "osquery/tls_hostname";
  fleetCert = "osquery/fleet_pem";
  fleetEnrollSecret = "osquery/enroll_secret";
in
{
  imports = [ ../sops.nix ];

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
}
