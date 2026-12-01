{
  username,
  pkgs,
  ...
}:
{
  virtualisation.docker.enable = true;
  networking.firewall.trustedInterfaces = [ "docker0" ];

  # host networking & DNS for the exherbo container
  systemd.nspawn.exherbo = {
    settings.Files.BindReadOnly = [ "/etc/resolv.conf" ];
    settings.Network.VirtualEthernet = false;
  };

  users.users.${username} = {
    extraGroups = [ "docker" ];
    packages = with pkgs; [
      docker-compose
    ];
  };
}
