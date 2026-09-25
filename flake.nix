{
 description = "My High Performance Nixos Setup";

 inputs = {
  #Pin system repositories to unstable for newest graphics and tools
  nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

  #Bridge homemanager config profiles
  home-manager = {
   url = "github:nix-community/home-manager";
   inputs.nixpkgs.follows = "nixpkgs";
  };

  #TUI epub reader ships own flake so we pull directly instead of repackaging by hand
  bookokrat = {
   url = "github:bugzmanov/bookokrat";
   inputs.nixpkgs.follows = "nixpkgs";
  };

  heliumnix = {
    url = "git+https://codeberg.org/rozodru/heliumnix.git";
    inputs.nixpkgs.follows = "nixpkgs";
  };
 };

 outputs = { self, nixpkgs, home-manager, bookokrat, ...}@inputs: {
  nixosConfigurations = {
   #This hostname variable must match the one inside configuration.nix
   VDNHk = nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    modules = [
     ./configuration.nix
     home-manager.nixosModules.home-manager
     {
 home-manager.useGlobalPkgs = true;
 home-manager.useUserPackages = true;
 #
 #
 home-manager.extraSpecialArgs = { inherit bookokrat; };
 home-manager.users.artyom = import ./home.nix;
       }
            ];
          };
        };
      };
     }
