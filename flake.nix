{
  description = "Nixos config flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Official OpenCode flake: builds from source with Bun (tracking upstream dev).
    # Follow this flake's nixpkgs so the whole graph shares one package set.
    opencode = {
      url = "github:anomalyco/opencode";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs@{ nixpkgs, home-manager, self, ... }: {
    nixosConfigurations = {
      nixos = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; host = { isVirtualbox = true; }; };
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
