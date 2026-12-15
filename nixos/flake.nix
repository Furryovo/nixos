{
  inputs = {

    # https://github.com/NixOS/nixpkgs/tree/nixos-unstable
    nixpkgs = {
      type = "github";
      owner = "NixOS";
      repo = "nixpkgs";
      ref = "nixos-unstable";
    };

      # https://github.com/nix-community/NUR
    NUR = {
      type = "github";
      owner = "nix-community";
      repo = "NUR";
      ref = "main";
      inputs.nixpkgs.follows = "nixpkgs";
    }; 

      # https://github.com/nix-community/home-manager
    home-manager = {
      type = "github";
      owner = "nix-community";
      repo = "home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

      # https://github.com/hyprwm/hyprscreenshot
    hyprscreenshot = {
      type = "github";
      owner = "hyprwm";
      repo = "hyprscreenshot";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, NUR, home-manager, hyprscreenshot, ... }@inputs: {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";   
    specialArgs = { inherit inputs; };
      modules = [
        { nix.settings.experimental-features = [ "nix-command" "flakes" ]; }
        ./configuration.nix   
        NUR.modules.nixos.default       
          home-manager.nixosModules.default
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              extraSpecialArgs = { inherit inputs; };
              users.dragonfurryowo = import ./hyprland.nix;
            };
          }
        ];
      };
    };
}


