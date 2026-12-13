{
  hostConfig,
  scfg,
  name,
  lib,
  pkgs,
  ...
}: let
  inherit (scfg.endpoints) web;
  radicaleConfig = pkgs.writeText "radicale-config" (import ./config/config.nix {
    inherit hostConfig lib web;
  });
  webHost = if hostConfig.services.xray.masking.service == name then "|| Host(`www.${hostConfig.domain}`)" else "";
in {
  main = {
    # Run as root inside rootless container, mapping to worker on the host
    user = "0:0";
    volumes = [
      "${radicaleConfig}:/etc/radicale/config:ro"
      "${scfg.secrets.users.path}:/etc/radicale/users:ro"
      "${scfg.dataDir}:/var/lib/radicale"
      "/var/log/radicale:/var/log/radicale"
    ];
    ports = [
      "${hostConfig.mesh.hosts.${hostConfig.hostname}.internalIp}:${toString web.hostPort}:${toString web.containerPort}"
    ];
    labels = {
      "traefik.enable" = "true";
      "traefik.http.routers.radicale.rule" = "Host(`${web.subdomain}.${hostConfig.domain}`) ${webHost}";
      "traefik.docker.network" = "revproxy";
      "traefik.http.routers.radicale.service" = "radicale";
      "traefik.http.services.radicale.loadbalancer.server.port" = "${toString web.containerPort}";
      "traefik.http.routers.radicale.entrypoints" = "websec-exposed";
      "traefik.http.routers.radicale.tls" = "true";
      "traefik.http.routers.radicale.tls.certresolver" = "production";
    };
    network = [
      "revproxy.network"
    ];
    extraConfig = {
      Container = {
        Exec = "--config /etc/radicale/config";
      };
      Container.HealthCmd = "curl --fail --silent --show-error --max-time 3 http://127.0.0.1:${toString web.containerPort}/ > /dev/null";
      Unit = {
        Requires = ["sops-nix.service"];
        After = ["sops-nix.service"];
      };
    };
  };
}
