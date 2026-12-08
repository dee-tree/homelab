{pkgs,...}: let
  doas = import ./doas.nix {inherit pkgs;};
in
  pkgs.writeShellApplication {
    name = "test-ntfy-local";
    runtimeInputs = [doas];
    text = ''
      doas monitoring podman exec alertmanager \
          wget -qO- --post-data='[{"labels":{"alertname":"TestAlert","severity":"warning","host":"deelime"},"annotations":{"summary":"test"}}]' \
          --header='Content-Type: application/json' http://127.0.0.1:9093/api/v2/alerts
    '';
  }
