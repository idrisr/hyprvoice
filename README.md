# Hyprvoice (Home Manager)

This repository provides a Home Manager module and Nix flake packaging for Hyprvoice.

## Nix Flake Usage

### Add as a flake input

```nix
{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/25.11";
    home-manager.url = "github:nix-community/home-manager/release-25.11";
    hyprvoice = {
      url = "git+file:/home/hippoid/fun/hyprvoice";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
  };
}
```

### Overlay (optional, but recommended)

This makes `pkgs.hyprvoice` available automatically.

```nix
{
  outputs = { nixpkgs, hyprvoice, ... }: {
    overlays.default = hyprvoice.overlays.default;
  };
}
```

### Home Manager module

```nix
{ inputs, pkgs, ... }:
{
  imports = [
    inputs.hyprvoice.homeManagerModules.default
  ];

  services.hyprvoice.enable = true;
}
```

If you do **not** use the overlay, set the package explicitly:

```nix
services.hyprvoice.package = inputs.hyprvoice.packages.${pkgs.system}.hyprvoice;
```

### Configure the service

You can override the user systemd unit via `services.hyprvoice.userService` and extend
its PATH via `services.hyprvoice.extraPackages`.

```nix
services.hyprvoice.userService.Service.Environment = [
  "PIPEWIRE_RUNTIME_DIR=/run/pipewire"
  "PULSE_RUNTIME_PATH=/run/pulse"
];
```

## Run the VM test driver (interactive)

```bash
nix run .#hyprvoice-vm
```

This launches the NixOS test driver in interactive mode.
