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
      "${scfg.stateDir}:/var/lib/grafana"
      # "${secretsDir}/grafana-admin-password:/run/secrets/grafana-admin-password:ro" # TODO: sops password
    ];
    ports = ["${scfg.port}:3000"]; # TODO: internal address
    network = ["monitoring.network"];
    labels = {
    };
    environment = {
      GF_SECURITY_ADMIN_PASSWORD__FILE = "/run/secrets/grafana-admin-password"; # TODO: sops password
      GF_SERVER_ROOT_URL = "https://${scfg.subdomain}.${hostConfig.domain}";
    };
    extraConfig = {
      Container.HealthCmd = "wget -q --spider http://127.0.0.1:3000/api/health || exit 1";
      Unit = {
        # Requires = ["sops-nix.service"];
        # After = ["sops-nix.service"];
      };
    };
  };
}
