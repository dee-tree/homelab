{
  hostConfig,
  scfg,
  lib,
  pkgs,
  ...
}: let
  dynamicConfigDir = "/etc/traefik/dynamic/conf";
  certsDir = "/etc/traefik/certs";
  yaml = pkgs.formats.yaml {};
  crowdsecConf = pkgs.writeText "crowdsec.yaml" (import ./config/dynamic.crowdsec.yaml.nix {
    inherit lib;
    cfg = hostConfig;
  });

  ntfyConfig = yaml.generate "ntfy.yml" (import ./config/dynamic.ntfy.yml.nix {inherit hostConfig scfg lib;});
  grafanaConfig = yaml.generate "grafana.yml" (import ./config/dynamic.grafana.yml.nix {inherit hostConfig scfg lib;});
in {
  main = {
    volumes = ([
      "${crowdsecConf}:/${dynamicConfigDir}/crowdsec.yaml" # Routing/dynamic configuration
      "${hostConfig.services.crowdsec.secrets.traefik_bouncer_api_key.path}:/run/traefik/secrets/crowdsec-bouncer-key:ro" # crowdsec LAPI key
      "%t/podman/podman.sock:/var/run/docker.sock"
      "/var/lib/traefik/acme/acme.json:${certsDir}/acme.json" # SSL certificates
      "/var/lib/traefik/acme/acme-staging.json:${certsDir}/acme-staging.json" # SSL certificates

      "/var/log/traefik:/var/log/traefik"
    ] ++ lib.optional hostConfig.services.ntfy.enable "${ntfyConfig}:/${dynamicConfigDir}/ntfy.yaml")
    ++ lib.optional hostConfig.services.grafana.enable "${grafanaConfig}:/${dynamicConfigDir}/grafana.yaml";
    network = [
      "revproxy.network"
    ];
    ports = [
      "${hostConfig.mesh.hosts.${hostConfig.hostname}.internalIp}:80:88"
      "${hostConfig.mesh.hosts.${hostConfig.hostname}.internalIp}:443:4433"
    ];
    labels = {
      "traefik.enable" = "true";
      "traefik.http.routers.dashboard.rule" = "Host(`${scfg.subdomain}.${hostConfig.domain}`)";
      "traefik.http.routers.dashboard.service" = "api@internal";
      "traefik.http.routers.dashboard.entrypoints" = "websec";
      # "traefik.http.routers.dashboard.tls.certresolver" = "production"
      "traefik.http.routers.dashboard.tls" = "true";
    };
    extraConfig = {
      Container.Exec = builtins.concatStringsSep " " [
        # Providers
        "--providers.docker=true"
        "--providers.docker.endpoint=unix:///var/run/docker.sock"
        # Do not enable traefik for containers by default without explicit `traefik.enable=true` label
        "--providers.docker.exposedbydefault=false"
        "--providers.docker.network=revproxy"

        # Dynamic/routing configuration
        "--providers.file.directory=${dynamicConfigDir}"

        # Entry points
        # # "exposed" services are accessible from Internet
        "--entrypoints.web-exposed.address=:80"
        "--entrypoints.web-exposed.http.redirections.entrypoint.to=websec-exposed"
        "--entrypoints.web-exposed.http.redirections.entrypoint.scheme=https"
        "--entrypoints.web-exposed.http.aliasHeadersStrategy=delete"

        "--entrypoints.websec-exposed.address=:443"
        "--entrypoints.websec-exposed.http.tls=true"
        "--entrypoints.websec-exposed.http.tls.certresolver=production"
        "--entrypoints.websec-exposed.http.aliasHeadersStrategy=delete"
        # trust nginx & xray
        "--entrypoints.websec-exposed.proxyProtocol.trustedIPs=10.90.0.10/32,10.90.0.11/32"
        "--entrypoints.websec-exposed.http.middlewares=crowdsec@file"

        # # "non-exposed" services are accessible within LAN
        # TODO: requires investigation how to make it work
        "--entrypoints.web.address=:88"
        "--entrypoints.web.http.redirections.entrypoint.to=websec"
        "--entrypoints.web.http.redirections.entrypoint.scheme=https"
        "--entrypoints.web.http.aliasHeadersStrategy=delete"

        "--entrypoints.websec.address=:4433"
        "--entrypoints.websec.http.tls=true"
        "--entrypoints.websec.http.aliasHeadersStrategy=delete"
        # Inernal paths are not accessible outside for acme challenge.
        # - --entrypoints.websec.http.tls.certresolver=production

        # Certificates
        "--certificatesresolvers.staging.acme.email=${scfg.acme.email}"
        "--certificatesresolvers.staging.acme.storage=${certsDir}/acme-staging.json"
        "--certificatesresolvers.staging.acme.tlschallenge=true"
        "--certificatesresolvers.staging.acme.caserver=https://acme-staging-v02.api.letsencrypt.org/directory"

        "--certificatesresolvers.production.acme.email=${scfg.acme.email}"
        "--certificatesresolvers.production.acme.storage=${certsDir}/acme.json"
        "--certificatesresolvers.production.acme.tlschallenge=true"
        "--certificatesresolvers.production.acme.caserver=https://acme-v02.api.letsencrypt.org/directory"

        # Observability
        "--log.filePath=/var/log/traefik/traefik.log"
        "--log.format=json"
        "--log.maxAge=360"
        "--log.maxSize=5" # Mb
        "--log.level=WARN"
        # "--log.level=DEBUG"

        "--accesslog=true"
        "--accesslog.filePath=/var/log/traefik/access.log"
        "--accesslog.format=json"
        # - --accesslog.filters.statuscodes=200,300-302,400-404,500-504

        "--metrics.prometheus=${lib.boolToString scfg.enablePrometheusMetrics}" # TODO: prometheus configurable
        "--metrics.prometheus.addEntryPointsLabels=true"
        "--metrics.prometheus.addServicesLabels=true"
        "--entryPoints.metrics.address=:8001"
        "--metrics.prometheus.entryPoint=metrics"
        "--api.dashboard=${lib.boolToString scfg.enableDashboard}"
        "--api.insecure=false"

        "--ping" # for healthcheck

        # crowdsec plugin
        # https://github.com/maxlerebourg/crowdsec-bouncer-traefik-plugin
        "--experimental.plugins.bouncer.modulename=github.com/maxlerebourg/crowdsec-bouncer-traefik-plugin"
        "--experimental.plugins.bouncer.version=v${scfg.firewallBouncerVersion}"
      ];
      Container.HealthCmd = builtins.toJSON [
        "traefik"
        "healthcheck"
        "--ping"
      ];
      Container.AddHost = "monitoring:host-gateway";
      Unit = {
        Requires = ["podman.socket" "sops-nix.service"];
        After = ["podman.socket" "sops-nix.service"];
      };
    };
  };
}
