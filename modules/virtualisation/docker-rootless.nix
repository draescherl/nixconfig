{
  username,
  pkgs,
  ...
}:
{
  virtualisation.docker.rootless = {
    enable = true;
    setSocketVariable = true;
  };

  users.users.${username}.packages = with pkgs; [
    docker-compose
  ];
}
