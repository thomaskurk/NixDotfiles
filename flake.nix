{
  description = "NixOS Flake";
  inputs = {
    nixpkgs.url = "nixpkgs/nixos-26.11";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    ryoku = {
      url = "github:Ryoku-dev/Ryoku-on-NixOS";
      #inputs.imgborders.url = "github:mana-byte/imgborders";
    };
    helium-flake = {
      url = "github:oxcl/nix-flake-helium-browser";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    self,
    nixpkgs,
    home-manager,
    ryoku,
    spicetify-nix,
    helium-flake,
    ...
  }: {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = {inherit spicetify-nix;};
      modules = [
        ./configuration.nix
        ryoku.nixosModules.default
        home-manager.nixosModules.home-manager
        spicetify-nix.nixosModules.default
        {
          nixpkgs.overlays = [helium-flake.overlays.default];
        }
        {
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            users.thom17 = import ./home.nix;
            backupFileExtension = "backup";
          };
        }
      ];
    };
  };
}
