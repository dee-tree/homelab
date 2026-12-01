{
  hostConfig,
  config,
  scfg,
  lib,
  pkgs,
  ...
}: let
in {
  main = {
    volumes = [
      "${ntfyConfig}:/etc/ntfy/server.yml:ro"
      "${stateDir}/ntfy:/var/lib/ntfy"
    ];
    network = ["monitoring.network"];
    labels = {
    };
    exec = "serve";
    extraConfig = {
      Container.HealthCmd = ''wget -q --tries=1 http://localhost:2586/v1/health -O - | grep -Eq '"healthy"[[:space:]]*:[[:space:]]*true' || exit 1'';
      Unit = {
        # Requires = ["sops-nix.service"];
        # After = ["sops-nix.service"];
      };
    };
  };
}
