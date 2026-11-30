{
  description = "NixOS configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    nixvirt = {
      url = "github:AshleyYakeley/NixVirt";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, ... }@inputs:
    let
      # Helper function to create a system configuration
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
            # Host-specific configuration
            ./hosts/${hostname}/configuration.nix

            # Common modules shared across all systems
            ./modules/fonts.nix
            ./modules/login.nix
            ./modules/programs.nix
            ./modules/security.nix
            ./modules/system.nix
            ./modules/theme.nix
            ./modules/users.nix
            ./modules/virtualisation.nix
            ./modules/zen
          ]
          ++ extraModules; # Host-specific modules
        };
    in
    {
      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt-tree;

      nixosConfigurations = {
        # Desktop configuration
        desktop = mkSystem {
          hostname = "desktop";
          username = "lucas";
          extraModules = [
            ./modules/bluetooth.nix
            ./modules/desktops/sway.nix
            ./modules/gaming.nix
            ./modules/keyd.nix
            ./modules/nvidia.nix
          ];
        };

        # Work laptop configuration
        tuxedo = mkSystem {
          hostname = "tuxedo";
          username = "lucas";
          extraModules = [
            ./modules/bluetooth.nix
            ./modules/desktops/niri.nix
            ./modules/desktops/sway.nix
            ./modules/keyd.nix
            ./modules/power.nix
            ./modules/sandbox/host.nix
            ./modules/work
          ];
        };
      };
    };
}
