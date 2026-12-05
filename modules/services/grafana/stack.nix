{
  hostConfig,
  config,
  scfg,
  lib,
  pkgs,
  ...
}: let
  yaml = pkgs.formats.yaml {};

  datasources = yaml.generate "datasources.yaml" (import ./config/datasources.yaml.nix { inherit hostConfig scfg; });
  dashboardProvider = yaml.generate "dashboards.yaml" (import ./config/dashboards.yaml.nix { inherit hostConfig scfg; });

  nodeExporterDashboard = ./dashboards/node-exporter.json;
  dashboards = pkgs.runCommand "grafana-dashboards"
      { nativeBuildInputs = [ pkgs.jq pkgs.gnugrep ]; } ''
      mkdir -p $out/host
      cp ${nodeExporterDashboard} $out/host/node-exporter.json
    '';
in {
  main = {
    volumes = [
      "${scfg.stateDir}:/var/lib/grafana:U"
      "${datasources}:/etc/grafana/provisioning/datasources/datasources.yaml:ro"
      "${dashboardProvider}:/etc/grafana/provisioning/dashboards/dashboards.yaml:ro"
      "${dashboards}:/var/lib/grafana-dashboards:ro"
      "${scfg.secrets.admin_password.path}:/run/secrets/admin_password:ro"
    ];
    ports = ["3000:3000"]; # public exposure is avoided via ./firewall.nix rules
    network = ["monitoring.network"];
    labels = {
    };
    environment = {
      GF_SERVER_DOMAIN = "${scfg.subdomain}.${hostConfig.domain}";
      GF_SERVER_ROOT_URL = "https://${scfg.subdomain}.${hostConfig.domain}";
      GF_SECURITY_ADMIN_USER = scfg.adminUsername;
      GF_SECURITY_ADMIN_PASSWORD__FILE = "/run/secrets/admin_password";
      GF_USERS_ALLOW_SIGN_UP = "false";
      GF_AUTH_ANONYMOUS_ENABLED = "false";
      GF_ANALYTICS_REPORTING_ENABLED = "false";
      GF_ANALYTICS_CHECK_FOR_UPDATES = "false";
      GF_UNIFIED_ALERTING_ENABLED = "true";
      GF_UNIFIED_ALERTING_EXECUTE_ALERTS = "false"; # Avoids duplications with alertmanager
      GF_ALERTING_ENABLED = "false";  # Disables legacy alerting
    };
    extraConfig = {
      Container.HealthCmd = "curl -fsS http://127.0.0.1:3000/api/health";
      Unit = {
        Requires = ["sops-nix.service"];
        After = ["sops-nix.service"];
      };
    };
  };
}
