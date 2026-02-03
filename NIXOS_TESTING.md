# NixOS Module Testing

## 1) Add the flake input and module

```nix
# /etc/nixos/flake.nix (or your flake)
{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/25.11";
    hyprvoice.url = "path:/home/hippoid/fun/hyprvoice";
  };

  outputs = { self, nixpkgs, hyprvoice, ... }: {
    nixosConfigurations.<hostname> = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        hyprvoice.nixosModules.default
        ({ pkgs, ... }: {
          nixpkgs.overlays = [ hyprvoice.overlays.default ];
          services.hyprvoice.enable = true;
        })
      ];
    };
  };
}
```

## 2) Rebuild (test activation)

```bash
sudo nixos-rebuild test --flake /etc/nixos#<hostname>
```

## 3) Start the user service

Make sure you are in a Wayland session (WAYLAND_DISPLAY set), then:

```bash
systemctl --user start hyprvoice
systemctl --user status hyprvoice
journalctl --user -u hyprvoice -f
```

## 4) Smoke test the CLI

```bash
hyprvoice configure
hyprvoice status
hyprvoice toggle
```

Notes:
- The service is a user unit; it runs when your user session is active.
- To start at login: `systemctl --user enable --now hyprvoice`.
- The service waits for `WAYLAND_DISPLAY` and uses PipeWire, so run it in your graphical session.
