{ pkgs, hyprvoicePkg ? pkgs.hyprvoice }:

let
  user = "alice";
  uid = "1000";
  runtimeDir = "/run/user/${uid}";
in
pkgs.testers.nixosTest {
  name = "hyprvoice";

  nodes.machine = { ... }: {
    users.users.${user} = {
      isNormalUser = true;
      extraGroups = [ "audio" "wheel" "pipewire" ];
      linger = true;
    };

    services.getty.autologinUser = user;

    environment.systemPackages = [
      pkgs.pipewire
      pkgs.pulseaudio
      hyprvoicePkg
    ];

    security.rtkit.enable = true;
    services.pipewire = {
      enable = true;
      pulse.enable = true;
      alsa.enable = true;
      systemWide = true;
    };

    systemd.user.services.hyprvoice = {
      description = "Hyprvoice voice-to-text daemon";
      after = [ "pipewire.service" ];
      wants = [ "pipewire.service" ];
      wantedBy = [ "default.target" ];
      path = [
        pkgs.pipewire
        pkgs.wl-clipboard
        pkgs.wtype
        pkgs.libnotify
        pkgs.ydotool
      ];
      environment = {
        PIPEWIRE_RUNTIME_DIR = "/run/pipewire";
        PULSE_RUNTIME_PATH = "/run/pulse";
      };
      serviceConfig = {
        Type = "simple";
        ExecStart = "${hyprvoicePkg}/bin/hyprvoice serve";
        Restart = "on-failure";
        RestartSec = "5";
      };
    };
  };

  testScript = ''
    import shlex

    def as_user(cmd):
        return f"su - ${user} -c {shlex.quote(cmd)}"

    def as_pipewire(cmd):
        return f"su -s /bin/sh pipewire -c {shlex.quote(cmd)}"


    machine.wait_for_unit("multi-user.target")
    machine.wait_until_succeeds("test -d ${runtimeDir}")
    machine.succeed("loginctl enable-linger ${user}")

    machine.succeed("systemctl start pipewire pipewire-pulse")

    machine.succeed(as_pipewire("PULSE_RUNTIME_PATH=/run/pulse pactl load-module module-null-sink sink_name=hv_sink"))
    machine.succeed(as_pipewire("PULSE_RUNTIME_PATH=/run/pulse pactl list sources short | grep -q hv_sink.monitor"))

    machine.succeed(as_user("XDG_RUNTIME_DIR=${runtimeDir} systemctl --user start hyprvoice"))
    machine.wait_until_succeeds(as_user("XDG_RUNTIME_DIR=${runtimeDir} systemctl --user is-active hyprvoice"))
    machine.succeed(as_user("XDG_RUNTIME_DIR=${runtimeDir} hyprvoice status"))
    machine.succeed(as_user("XDG_RUNTIME_DIR=${runtimeDir} hyprvoice toggle"))
    machine.succeed(as_user("XDG_RUNTIME_DIR=${runtimeDir} hyprvoice cancel"))
    machine.succeed(as_user("XDG_RUNTIME_DIR=${runtimeDir} hyprvoice status | grep -qi idle"))
  '';
}
