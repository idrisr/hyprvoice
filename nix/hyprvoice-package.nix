{ lib, buildGoModule, fetchFromGitHub, go }:

buildGoModule rec {
  pname = "hyprvoice";
  version = "1.0.0";

  src = fetchFromGitHub {
    owner = "LeonardoTrapani";
    repo = "hyprvoice";
    rev = "v${version}";
    hash = "sha256-geIjm5vChQwO44eSw8E9Tp8d4QkL3IGIdI7Xvpz9Eu8=";
  };

  subPackages = [ "cmd/hyprvoice" ];
  inherit go;
  vendorHash = "sha256-b1IsFlhj+xTQT/4PzL97YjVjjS7TQtcIsbeK3dLOxR4=";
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
