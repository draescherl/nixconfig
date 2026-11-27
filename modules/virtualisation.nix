{
  username,
  pkgs,
  ...
}:
{
  virtualisation.docker = {
    rootless = {
      enable = true;
      setSocketVariable = true;
    };
  };

  # host networking & DNS for the exherbo container
  systemd.nspawn.exherbo = {
    settings.Files.BindReadOnly = [ "/etc/resolv.conf" ];
    settings.Network.VirtualEthernet = false;
  };

  users.users.${username}.packages = with pkgs; [
    docker-compose
  ];
}
