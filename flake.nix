{
  inputs.nixpkgs.url = "github:nixos/nixpkgs/25.11";
  inputs.flake-utils.url = "github:numtide/flake-utils";
  inputs.home-manager = {
    url = "github:nix-community/home-manager/release-25.11";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { self, nixpkgs, flake-utils, home-manager, ... }:
    flake-utils.lib.eachSystem [ "x86_64-linux" ]
      (system:
        let
          pkgs = import nixpkgs { inherit system; };
          hyprvoice = pkgs.callPackage ./nix/hyprvoice-package.nix { };
        in
        rec {
          packages = {
            inherit hyprvoice;
            default = hyprvoice;
          };

          apps = {
            hyprvoice = {
              type = "app";
              program = "${pkgs.lib.getExe hyprvoice}";
              meta = { description = "Run the Hyprvoice CLI."; };
            };
            default = {
              type = "app";
              program = "${pkgs.lib.getExe hyprvoice}";
              meta = { description = "Run the Hyprvoice CLI."; };
            };
          };

          checks = {
            hyprvoice-build = hyprvoice;
          };


        })
    // {
      homeManagerModules.hyprvoice = import ./home-manager/hyprvoice.nix;
      homeManagerModules.default = self.homeManagerModules.hyprvoice;

      overlays.default = final: _prev: {
        hyprvoice = self.packages.${final.system}.hyprvoice;
      };
    };
}
