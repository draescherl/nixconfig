{ hostname, ... }:
{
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
