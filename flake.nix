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
          hyprvoiceTest = import ./nixos/tests/hyprvoice.nix {
            inherit pkgs;
            hyprvoicePkg = hyprvoice;
            homeManagerNixosModule = home-manager.nixosModules.home-manager;
            homeManagerModule = self.homeManagerModules.hyprvoice;
          };
          hyprvoiceTestDriver = hyprvoiceTest.driverInteractive or hyprvoiceTest;
          hyprvoiceTestApp = pkgs.writeShellApplication {
            name = "hyprvoice-vm";
            text = ''
              exec ${hyprvoiceTestDriver}/bin/nixos-test-driver --interactive
            '';
          };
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
            hyprvoice-vm = {
              type = "app";
              program = "${pkgs.lib.getExe hyprvoiceTestApp}";
              meta = { description = "Run the Hyprvoice NixOS test driver interactively."; };
            };
            default = {
              type = "app";
              program = "${pkgs.lib.getExe hyprvoiceTestApp}";
              meta = { description = "Run the Hyprvoice NixOS test driver interactively."; };
            };
          };

          nixosTests = {
            hyprvoice = hyprvoiceTest;
          };

          checks = {
            hyprvoice-build = hyprvoice;
            hyprvoice-nixos-test = nixosTests.hyprvoice;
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
