{
  description = "Tinbell's NixOS configuration (niri + Noctalia desktop)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Noctalia desktop shell. Do not add inputs.nixpkgs.follows here:
    # overriding its inputs changes the derivation hash and misses the
    # upstream binary cache.
    noctalia.url = "github:noctalia-dev/noctalia";
  };

  outputs =
    { self, nixpkgs, home-manager, ... }@inputs:
    {
      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          ./configuration.nix
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            # First adoption on an existing home: move colliding unmanaged
            # files (e.g. ~/.bashrc, ~/.config/mimeapps.list) aside as
            # *.hm-backup instead of aborting activation.
            home-manager.backupFileExtension = "hm-backup";
            home-manager.extraSpecialArgs = { inherit inputs; };
            home-manager.users.tinbell = import ./home/tinbell.nix;
          }
        ];
      };

      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt;
    };
}
