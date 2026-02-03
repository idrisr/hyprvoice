{ lib, buildGoModule, fetchFromGitHub, go }:

buildGoModule {
  pname = "hyprvoice";
  version = "0.1.13";

  src = fetchFromGitHub {
    owner = "LeonardoTrapani";
    repo = "hyprvoice";
    rev = "v0.1.13";
    hash = "sha256-mQZ06Go0p9ZeXci6bJCwCiJCkQkcmIcBp2UDb4y33to=";
  };

  subPackages = [ "cmd/hyprvoice" ];
  inherit go;
  vendorHash = "sha256-qYZGccprn+pRbpVeO1qzSOb8yz/j/jdzPMxFyIB9BNA=";
  ldflags = [ "-s" "-w" ];

  postInstall = ''
    install -Dm644 packaging/hyprvoice.service \
      $out/lib/systemd/user/hyprvoice.service
  '';

  meta = with lib; {
    description = "Voice-powered typing for Wayland/Hyprland";
    homepage = "https://github.com/leonardotrapani/hyprvoice";
    license = licenses.mit;
    mainProgram = "hyprvoice";
  };
}
