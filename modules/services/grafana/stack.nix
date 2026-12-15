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

  db = {
    username = "grafana";
    name = "grafana";
  };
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
    environmentFile = [ config.sops.templates."postgres.env".path ];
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

      GF_DATABASE_TYPE          = "postgres";
      GF_DATABASE_HOST          = "grafana-postgres:5432";
      GF_DATABASE_NAME          = db.name;
      GF_DATABASE_USER          = db.username;
      GF_DATABASE_SSL_MODE      = "disable";
      GF_DATABASE_MAX_OPEN_CONN = "25";
    };
    extraConfig = {
      Container.HealthCmd = "curl -fsS http://localhost:${toString web.containerPort}/${web.path}";
      Unit = {
        Requires = ["sops-nix.service" "podman-grafana-postgres.service"];
        After = ["sops-nix.service" "podman-grafana-postgres.service"];
      };
    };
  };

  postgres = {
    image = "${scfg.postgres.image}:${scfg.postgres.label}";
    environmentFile = [ config.sops.templates."postgres.env".path ];
    volumes = [
      "${scfg.dbDir}:/var/lib/postgresql" # keep in mind that data directory changed for postgres 18+
    ];
    environment = {
      POSTGRES_DB   = db.name;
      POSTGRES_USER = db.username;
    };
    extraConfig = {
      Container.HealthCmd = "pg_isready -U $POSTGRES_USER -d $POSTGRES_DB";
      Unit = {
        Requires = ["sops-nix.service"];
        After = ["sops-nix.service"];
      };
    };
  };
}
