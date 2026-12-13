{
  hostConfig,
  config,
  scfg,
  lib,
  pkgs,
  ...
}: let
  yaml = pkgs.formats.yaml {};
  inherit (scfg.endpoints) web;

  datasources = yaml.generate "datasources.yaml" (import ./config/datasources.yaml.nix { inherit hostConfig scfg; });
  dashboardProvider = yaml.generate "dashboards.yaml" (import ./config/dashboards.yaml.nix { inherit hostConfig scfg; });

  nodeExporterDashboard = ./dashboards/node-exporter.json;
  blackboxExporterDashboard = ./dashboards/blackbox-exporter.json;
  dashboards = pkgs.runCommand "grafana-dashboards"
      { nativeBuildInputs = [ pkgs.jq pkgs.gnugrep ]; } ''
      mkdir -p $out/host
      cp ${nodeExporterDashboard} $out/host/node-exporter.json
      cp ${blackboxExporterDashboard} $out/host/blackbox.json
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
    ports = ["${toString web.hostPort}:${toString web.containerPort}"]; # public exposure is avoided via ./firewall.nix rules
    network = ["monitoring.network"];
    labels = {
    };
    environment = {
      GF_SERVER_DOMAIN = "${web.subdomain}.${hostConfig.domain}";
      GF_SERVER_ROOT_URL = "https://${web.subdomain}.${hostConfig.domain}";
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
      Container.HealthCmd = "curl -fsS http://localhost:${toString web.containerPort}/${web.path}";
      Unit = {
        Requires = ["sops-nix.service"];
        After = ["sops-nix.service"];
      };
    };
  };
}
