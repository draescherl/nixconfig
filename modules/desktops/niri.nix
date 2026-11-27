{
  pkgs,
  ...
}:
{
  programs.niri.enable = true;

  # https://nixos.wiki/wiki/Nautilus
  services.gvfs.enable = true;

  environment.systemPackages = with pkgs; [
    noctalia
    adwaita-icon-theme
    gnome-text-editor
    loupe
    nautilus
    papers
    pulseaudio
    vlc
    wev
    wl-clip-persist
    wl-clipboard
  ];
}
