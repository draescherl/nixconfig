{ config, ... }:
{
  # Completes once the clock is synchronized over the network, for units that
  # need a correct clock. Unlike systemd-time-wait-sync it does not hold back
  # time-sync.target, which would block unrelated units when offline.
  systemd.services.clock-synced = {
    description = "Wait until the clock is synchronized";
    wantedBy = [ "sysinit.target" ];
    # Without default dependencies sysinit.target does not wait for this unit.
    unitConfig.DefaultDependencies = false;
    conflicts = [ "shutdown.target" ];
    before = [ "shutdown.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      TimeoutStartSec = "infinity";
      ExecStart = "${config.systemd.package}/lib/systemd/systemd-time-wait-sync";
    };
  };
}
