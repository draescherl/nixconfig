{
  config,
  hostname,
  username,
  ...
}:
{
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];

    auto-optimise-store = true;

    trusted-users = [ username ];
  };

  nixpkgs.config.allowUnfree = true;

  # audio
  security.rtkit.enable = true;
  services.pipewire.alsa.support32Bit = true;

  # boot
  boot.loader = {
    systemd-boot.enable = true;
    efi.canTouchEfiVariables = true;
  };

  # for building ARM packages for my raspberrypi
  boot.binfmt.emulatedSystems = [ "aarch64-linux" ];

  # locale
  services.xserver.xkb = {
    layout = "fr";
    variant = "azerty";
  };
  time.timeZone = "Europe/Paris";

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

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "fr_FR.UTF-8";
    LC_IDENTIFICATION = "fr_FR.UTF-8";
    LC_MEASUREMENT = "fr_FR.UTF-8";
    LC_MONETARY = "fr_FR.UTF-8";
    LC_NAME = "fr_FR.UTF-8";
    LC_NUMERIC = "fr_FR.UTF-8";
    LC_PAPER = "fr_FR.UTF-8";
    LC_TELEPHONE = "fr_FR.UTF-8";
    LC_TIME = "fr_FR.UTF-8";
  };
  console.keyMap = "fr";

  # networking
  networking.hostName = hostname;
  # Not strictly necessary as long as noctalia is enabled, but kept as a
  # safety net against accidental removal.
  networking.networkmanager.enable = true;

  # printing
  services.printing.enable = true;

  # network printer discovery (mDNS/DNS-SD) for driverless (IPP Everywhere) printing
  services.avahi = {
    enable = true;
    nssmdns4 = true;
  };
}
