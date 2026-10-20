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
            # input (heliumnix, and whatever gets added later) is
            # reachable there as `inputs.<name>` without touching this line
            # again every time a new package-flake gets added.
            home-manager.extraSpecialArgs = { inherit inputs; };

            home-manager.users.artyom = import ./home.nix;
          }
        ];
      };
    };

    # `nix develop .#suckless` (run in ~/dots/nixos) gives a shell with
    # everything needed to build dwm/st/dmenu/slstatus by hand: compiler,
    # X11 libs, pkg-config. Handy for a quick `make` compile check.
    devShells.x86_64-linux.suckless =
      let pkgs = nixpkgs.legacyPackages.x86_64-linux;
      in pkgs.mkShell {
        # reuse the build inputs of the stock packages, so library names
        # can never go stale
        inputsFrom = [ pkgs.dwm pkgs.st pkgs.dmenu pkgs.slstatus ];
        packages = with pkgs; [
          harfbuzz  # needed by some st patches (ligatures)
          bear      # `bear -- make` writes compile_commands.json for clangd
        ];
      };
  };
}
