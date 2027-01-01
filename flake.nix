{
  description = "NixOS Flake";
  inputs = {
    nixpkgs.url = "nixpkgs/nixos-26.11";
    qylock = {
      url = "github:Darkkal44/qylock";
      inputs.nixpkgs.url = "github:NixOS/nixpkgs/e7439b6b14ad3cc35d05608ebca9bce01a25f5f8";
    };
    noctalia.url = "github:noctalia-dev/noctalia/cachix";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    helium-flake = {
      url = "github:oxcl/nix-flake-helium-browser";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    grub-theme = {
      url = "path:/home/thom17/Documents/grub-theme";
      flake = false;
    };
  };

  outputs = {
    self,
    nixpkgs,
    home-manager,
    spicetify-nix,
    helium-flake,
    noctalia,
    grub-theme,
    qylock,
    ...
  }: {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = {inherit spicetify-nix grub-theme qylock;};
      modules = [
        ./configuration.nix
        home-manager.nixosModules.home-manager
        noctalia.nixosModules.default
        spicetify-nix.nixosModules.default
        qylock.nixosModules.default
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
