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

    # Declarative libvirt domains. Use the FlakeHub release, not the
    # frequently-broken master branch.
    NixVirt = {
      url = "https://flakehub.com/f/AshleyYakeley/NixVirt/*.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { self, nixpkgs, home-manager, ... }@inputs:
    {
      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          ./configuration.nix
          inputs.NixVirt.nixosModules.default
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

      # Einklang: REGZA PC D714/T7KW, browser + office only.
      nixosConfigurations.Einklang = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          ./hosts/einklang/configuration.nix
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "hm-backup";
            home-manager.extraSpecialArgs = { inherit inputs; };
            home-manager.users.tinbell = import ./home/einklang.nix;
          }
        ];
      };

      # ErvaTronc: headless compute helper wired directly to iwami.
      nixosConfigurations.ErvaTronc = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [ ./hosts/ervatronc/configuration.nix ];
      };

      # Sofya: home PC desktop + local LLM.
      nixosConfigurations.Sofya = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          ./hosts/sofya/configuration.nix
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "hm-backup";
            home-manager.extraSpecialArgs = { inherit inputs; };
            home-manager.users.tinbell = import ./home/tinbell.nix;
          }
        ];
      };

      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt;
    };
}
