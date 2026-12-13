{
  hostConfig,
  config,
  scfg,
  name,
  lib,
  pkgs,
  ...
}: let
  inherit (scfg.endpoints) web;
  livesyncConfig = pkgs.writeText "livesync.ini" (import ./config/livesync.ini.nix {inherit hostConfig lib;});
  webHost = if hostConfig.services.xray.masking.service == name then "|| Host(`www.${hostConfig.domain}`)" else "";
in {
  main = {
    volumes = [
      "${scfg.dataDir}:/opt/couchdb/data"
      "${livesyncConfig}:/opt/couchdb/etc/local.ini:ro"
      "/var/log/obsidian-livesync/:/var/log/obsidian-livesync"
    ];
    network = [
      "revproxy.network"
    ];
    ports = [
      "${hostConfig.mesh.hosts.${hostConfig.hostname}.internalIp}:${toString web.hostPort}:${toString web.containerPort}"
    ];
    labels = {
      "traefik.enable" = "true";
      # "traefik.http.routers.obsidian.rule" = "Host(`${scfg.subdomain}.${hostConfig.domain}`) && (Path(`/`) || Path(`/_session`) || PathRegexp(`^/obsidian(/.*)\$`))";
      "traefik.http.routers.obsidian.rule" = "Host(`${web.subdomain}.${hostConfig.domain}`) ${webHost}";
      "traefik.docker.network" = "revproxy";
      "traefik.http.routers.obsidian.service" = "obsidian";
      "traefik.http.services.obsidian.loadbalancer.server.port" = "${toString web.containerPort}";
      "traefik.http.routers.obsidian.entrypoints" = "websec,websec-exposed";
      "traefik.http.routers.obsidian.tls" = "true";
      "traefik.http.routers.obsidian.tls.certresolver" = "production";
    };
    environmentFile = [ config.sops.templates."obsidian-livesync.env".path ];
    extraConfig = {
      Container.HealthCmd = ''curl -fsS -u "$COUCHDB_USER:$COUCHDB_PASSWORD" http://127.0.0.1:${toString web.containerPort}/_up'';
      Unit = {
        Requires = ["sops-nix.service"];
        After = ["sops-nix.service"];
      };
    };
  };
}
