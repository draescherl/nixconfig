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
    filesConfig.BindReadOnly = [ "/etc/resolv.conf" ];
    networkConfig.VirtualEthernet = false;
  };

  users.users.${username}.packages = with pkgs; [
    docker-compose
  ];
}
