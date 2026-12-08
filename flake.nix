{
  description = "NixOS + home-manager config";

  inputs = {
    # Base channel. Change to "github:NixOS/nixpkgs/nixos-26.11" once that branch exists.
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    # Source for pkgs.unstable.* (VS Code and a few others). Stays on unstable.
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixflix = {
      url = "github:kiriwalawren/nixflix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-vscode-extensions = {
      url = "github:nix-community/nix-vscode-extensions";
      inputs.nixpkgs.follows = "nixpkgs";
    };

  };

  outputs = { nixpkgs, home-manager, ... }@inputs:
    let
      system = "x86_64-linux";

      unstableOverlay = _final: _prev: {
        unstable = import inputs.nixpkgs-unstable {
          inherit system;
          config.allowUnfree = true;
          overlays = [ inputs.nix-vscode-extensions.overlays.default ];
        };
      };

      overlays = [ unstableOverlay ];

      pkgs = import nixpkgs {
        inherit system overlays;
        config.allowUnfree = true;
      };

      mkHost = hostName: modules:
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { inherit inputs; };
          modules = modules ++ [
            {
              networking.hostName = hostName;
              nixpkgs.config.allowUnfree = true;
              nixpkgs.overlays = overlays;
            }
          ];
        };
    in
    {
      nixosConfigurations = {
        thinkpad = mkHost "thinkpad" [ ./hosts/thinkpad ];

        # precision = mkHost "precision" [
        #   ./hosts/precision
        #   inputs.nixflix.nixosModules.default
        # ];

        # deskmini = mkHost "deskmini" [ ./hosts/deskmini ];
      };

      # home-manager on the CachyOS workstation
      homeConfigurations."john@cachyos" = home-manager.lib.homeManagerConfiguration {
        pkgs = pkgs.unstable;
        modules = [ ./home/cachyos.nix ];
        extraSpecialArgs = { inherit inputs; };
      };
    };
}