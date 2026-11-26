{
  description = "NixOS configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    noctalia = {
      url = "github:noctalia-dev/noctalia";
    };
    mangowm = {
      url = "github:mangowm/mango";
      inputs.nixpkgs.follows = "nixpkgs";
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
    {
      nixpkgs,
      zen-browser,
      noctalia,
      mangowm,
      nixvirt,
      sops-nix,
      ...
    }:
    let
      # Helper function to create a system configuration
      mkSystem =
        {
          system,
          hostname,
          username,
          extraModules ? [ ],
        }:
        nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit system hostname username;
            zen = zen-browser.packages.${system}.default;
            noctalia = noctalia.packages.${system}.default;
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
            mangowm.nixosModules.mango
          ]
          ++ extraModules; # Host-specific modules
        };
    in
    {
      nixosConfigurations = {
        # Desktop configuration
        desktop = mkSystem {
          system = "x86_64-linux";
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
          system = "x86_64-linux";
          hostname = "tuxedo";
          username = "lucas";
          extraModules = [
            ./modules/bluetooth.nix
            ./modules/desktops/niri.nix
            ./modules/desktops/sway.nix
            ./modules/keyd.nix
            ./modules/power.nix
            ./modules/sandbox/host.nix
            ./modules/wireguard.nix
            ./modules/work.nix
            nixvirt.nixosModules.default
            sops-nix.nixosModules.sops
          ];
        };
      };
    };
}
