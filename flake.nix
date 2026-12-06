# for flakes schema:
# https://nixos.wiki/wiki/Flakes
{
  description = "This is: The Config.";
  inputs = {
    # Stable channel: fewer breaking changes between updates.
    # When a new release is out (e.g. 26.11), bump both versions together.
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-26.05-darwin";

    # Use for individual packages that need to be newer than stable,
    # see pkgs-unstable in modules/home-manager/common.nix
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixpkgs-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    tinted-shell = {
      url = "github:tinted-theming/tinted-shell/main";
      flake = false;
    };

    # pi coding agent, built from upstream's stable branch (newer than nixpkgs).
    # No nixpkgs.follows on purpose: use the nixpkgs pi is tested with.
    pi.url = "github:earendil-works/pi/stable";
  };

  outputs = inputs@{ nixpkgs, home-manager, ... }:
    let
      # Import nixpkgs with the allowUnfree configuration
      pkgs = import nixpkgs {
        config = {
          allowUnfree = true;
        };
        system = "aarch64-darwin";
      };
    in
    {
      homeConfigurations = {
        mbp14-personal = home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          modules = [
            ./modules/home-manager/mbp14-personal.nix
          ];
          extraSpecialArgs = {
            inherit inputs;
          };
        };

        mbp14-work = home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          modules = [
            ./modules/home-manager/mbp14-work.nix
          ];
          extraSpecialArgs = {
            inherit inputs;
          };
        };
      };
    };
}
