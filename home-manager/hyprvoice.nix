{ config, lib, pkgs, ... }:

let
  cfg = config.services.hyprvoice;

  baseService = {
    description = "Hyprvoice voice-to-text daemon";
    documentation = [ "https://github.com/leonardotrapani/hyprvoice" ];
    after = [ "pipewire.service" ];
    wants = [ "pipewire.service" ];
    wantedBy = [ "default.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = "${cfg.package}/bin/hyprvoice serve";
      ExecStartPre = [
        "${pkgs.systemd}/bin/systemctl --user import-environment WAYLAND_DISPLAY XDG_RUNTIME_DIR"
        "${pkgs.bash}/bin/sh -c 'until [ -n \"$WAYLAND_DISPLAY\" ]; do ${pkgs.coreutils}/bin/sleep 0.1; done'"
      ];
      Restart = "on-failure";
      RestartSec = "5";
    };
  };

in
{
  options.services.hyprvoice = {
    enable = lib.mkEnableOption "Hyprvoice voice-to-text daemon";

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.hyprvoice;
      defaultText = "pkgs.hyprvoice";
      description = "Hyprvoice package to use for the service.";
    };

    extraPackages = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ ];
      description = "Extra packages to add to the systemd user service PATH.";
    };

    userService = lib.mkOption {
      type = lib.types.attrs;
      default = { };
      description = "Additional systemd user service options merged into the default service.";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [ cfg.package ];

    systemd.user.services.hyprvoice = lib.recursiveUpdate baseService cfg.userService // {
      path = [
        pkgs.pipewire
        pkgs.wl-clipboard
        pkgs.wtype
        pkgs.libnotify
        pkgs.ydotool
      ] ++ cfg.extraPackages;
    };
  };
}
