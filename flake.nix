{
  description = "Nixos config flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Official OpenCode flake: builds from source with Bun (tracking upstream dev).
    # Keeps its own nixpkgs pin for Bun 1.4.4; the project's nixpkgs is older.
    opencode = {
      url = "github:anomalyco/opencode";
    };
  };

  outputs = inputs@{ nixpkgs, home-manager, self, ... }: {
    nixosConfigurations = {
      nixos = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };  # Pass inputs here
        modules = [
          ./hosts/default/configuration.nix
          home-manager.nixosModules.home-manager 
          {
          	home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = { inherit inputs; };
            home-manager.users.eagle = import ./hosts/default/home.nix;	
          }
        ];
      };
    };
  };
}
