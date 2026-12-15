{
  username,
  ...
}:
{
  # Enable and unlock the gnome-keyring login keyring at greetd login.
  security.pam.services.greetd.enableGnomeKeyring = true;

  services.displayManager.noctalia-greeter = {
    enable = true;
    passwordlessSyncUsers = [ username ];
    settings = {
      appearance.hide_logo = true;
      cursor.size = 24;
      keyboard.layout = "fr";
      output = {
        name = "Micro-Star Int'l Co., Ltd. MPG 341QR X36 0x01010101";
        width = 3440;
        height = 1440;
        refresh_rate = 360;
      };
      user.default = username;
    };
  };
}
