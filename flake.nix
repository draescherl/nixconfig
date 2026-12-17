{
  description = "NixOS configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    luciole.url = "github:noctalia-dev/luciole";
  };

  outputs =
    { nixpkgs, ... }@inputs:
    let
      # Helper function to create a system configuration.
      mkSystem =
        {
          hostname,
          username,
          extraModules ? [ ],
        }:
        nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit hostname username inputs;
          };
          modules = [
            # Host-specific configuration.
            ./hosts/${hostname}/configuration.nix

            # Common modules shared across all systems.
            ./modules/fonts.nix
            ./modules/login.nix
            ./modules/nix.nix
            ./modules/programs.nix
            ./modules/security.nix
            ./modules/system.nix
            ./modules/theme.nix
            ./modules/users.nix
          ]
          ++ extraModules; # Host-specific modules.
        };
    in
    {
      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt-tree;

      nixosConfigurations = {
        # Desktop configuration.
        desktop = mkSystem {
          hostname = "desktop";
          username = "lucas";
          extraModules = [
            ./modules/desktops/sway.nix
            ./modules/desktops/umbriel.nix
            ./modules/gaming.nix
            ./modules/keyd.nix
            ./modules/nvidia.nix
            ./modules/virtualisation/docker-rootless.nix
          ];
        };

        # Work laptop configuration.
        tuxedo = mkSystem {
          hostname = "tuxedo";
          username = "lucas";
          extraModules = [
            ./modules/clock-synced.nix
            ./modules/desktops/niri.nix
            ./modules/desktops/sway.nix
            ./modules/keyd.nix
            ./modules/sops.nix
            ./modules/virtualisation/docker-rootful.nix
            ./modules/virtualisation/systemd-nspawn.nix
            ./modules/work
          ];
        };
      };
    };
}
