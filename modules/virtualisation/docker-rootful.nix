{
  username,
  pkgs,
  ...
}:
{
  virtualisation.docker.enable = true;
  networking.firewall.trustedInterfaces = [ "docker0" ];

  users.users.${username} = {
    extraGroups = [ "docker" ];
    packages = with pkgs; [
      docker-compose
    ];
  };
}
