{
  config,
  inputs,
  username,
  ...
}:
{
  imports = [ inputs.home-manager.nixosModules.home-manager ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    # Zen's own profiles.ini is replaced by the generated one.
    backupFileExtension = "hm-backup";

    users.${username} = {
      imports = [
        inputs.zen-browser.homeModules.beta
        ./extensions.nix
        ./mods.nix
        ./search.nix
        ./settings.nix
        ./shortcuts.nix
        ./spaces.nix
      ];

      home.stateVersion = config.system.stateVersion;

      programs.zen-browser.enable = true;
    };
  };
}
