{ ... }:
{
  # Host networking and DNS for the exherbo container.
  systemd.nspawn.exherbo = {
    settings.Files.BindReadOnly = [ "/etc/resolv.conf" ];
    settings.Network.VirtualEthernet = false;
  };
}
