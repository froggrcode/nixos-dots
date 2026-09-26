{
  description = "My High Performance Nixos Setup";

  inputs = {
    # Pin system repositories to unstable for newest graphics and tools
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    # Bridge home-manager config profiles
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # TUI epub reader ships its own flake, so we pull it directly
    # instead of repackaging it by hand
    bookokrat = {
      url = "github:bugzmanov/bookokrat";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Helium browser — also ships its own flake
    heliumnix = {
      url = "git+https://codeberg.org/rozodru/heliumnix.git";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, home-manager, ... }@inputs: {
    nixosConfigurations = {
      # This hostname must match networking.hostName in configuration.nix
      VDNHk = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ./configuration.nix
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;

            # Pass the whole `inputs` set through to home.nix, so any flake
            # input (bookokrat, heliumnix, and whatever gets added later) is
            # reachable there as `inputs.<name>` without touching this line
            # again every time a new package-flake gets added.
            home-manager.extraSpecialArgs = { inherit inputs; };

            home-manager.users.artyom = import ./home.nix;
          }
        ];
      };
    };
  };
}
