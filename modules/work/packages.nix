{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    clever-tools
    glab
    slack
  ];
}
