{
  pkgs,
  ...
}:
{
  hardware.graphics.enable = true;
  environment.variables.XDG_RUNTIME_DIR = "/run/user/$UID";

  # https://nixos.wiki/wiki/Nautilus
  services.gvfs.enable = true;

  # Under Sway (XDG_CURRENT_DESKTOP=sway) the gtk portal isn't picked up
  # automatically (it declares UseIn=gnome), so route the Settings
  # interface to it explicitly. This is what feeds color-scheme to apps.
  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
    # With several monitors the wlr portal needs a picker to choose which
    # one to share. Its default pickers are not installed.
    wlr = {
      enable = true;
      settings.screencast = {
        chooser_type = "simple";
        chooser_cmd = "${pkgs.slurp}/bin/slurp -f %o -or";
      };
    };
    config.common."org.freedesktop.impl.portal.Settings" = [ "gtk" ];
  };

  programs.sway = {
    enable = true;
    package = pkgs.swayfx;
    wrapperFeatures.gtk = true;
    extraPackages = [
      pkgs.noctalia
      pkgs.adwaita-icon-theme
      pkgs.gnome-text-editor
      pkgs.loupe
      pkgs.nautilus
      pkgs.papers
      pkgs.sway-contrib.grimshot
      pkgs.vlc
      pkgs.wev
      pkgs.wl-clip-persist
      pkgs.wl-clipboard
    ];
    extraOptions = [
      "--unsupported-gpu"
    ];
  };
}
