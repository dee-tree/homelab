{
  config,
  hostConfig,
  scfg,
  name,
  lib,
  pkgs,
  ...
}: let
  inherit (scfg.endpoints) web;
  yaml = pkgs.formats.yaml {};
  librechatConfig = yaml.generate "librechat.yaml" (import ./config/librechat.yaml.nix {
    #   inherit hostConfig lib web;
  });
  searxngConfig = yaml.generate "searxng.yaml" (import ./config/searxng.yaml.nix {});
  webHost =
    if hostConfig.services.xray.masking.service == name
    then "|| Host(`www.${hostConfig.domain}`)"
    else "";
  net = "librechat";
in {
  main = {
    # Run as root inside rootless container, mapping to worker on the host
    volumes = [
      "${librechatConfig}:/app/librechat.yaml:ro"
      "${scfg.dataDir}/uploads:/app/client/public/uploads:U"
      "${scfg.dataDir}/images:/app/client/public/images:U"
      "/var/log/librechat:/app/api/logs:U"
    ];
    ports = [
      "${hostConfig.mesh.hosts.${hostConfig.hostname}.internalIp}:${toString web.hostPort}:${toString web.containerPort}"
    ];
    labels = {
      "traefik.enable" = "true";
      "traefik.http.routers.librechat.rule" = "Host(`${web.subdomain}.${hostConfig.domain}`) ${webHost}";
      "traefik.docker.network" = "revproxy";
      "traefik.http.routers.librechat.service" = "librechat";
      "traefik.http.services.librechat.loadbalancer.server.port" = "${toString web.containerPort}";
      "traefik.http.routers.librechat.entrypoints" = "websec-exposed";
      "traefik.http.routers.librechat.tls" = "true";
      "traefik.http.routers.librechat.tls.certresolver" = "production";
    };
    environmentFile = [config.sops.templates."librechat.env".path];
    environment = {
      HOST = "0.0.0.0";
      PORT = "${toString web.containerPort}";
      MONGO_URI = "mongodb://librechat-mongo:27017/LibreChat";
      MEILI_HOST = "http://librechat-meili:7700";
      SEARCH = "true";
      DOMAIN_CLIENT = "https://${web.subdomain}${hostConfig.domain}";
      DOMAIN_SERVER = "https://${web.subdomain}${hostConfig.domain}";
      ALLOW_REGISTRATION = "false";
      ALLOW_EMAIL_LOGIN = "true";
      SCHEDULES_SINGLE_PROCESS = true; # Allows Scheduled Chats without Redis; only for single deployment
    };
    network = [
      "revproxy.network"
      net # TODO: looks like it's not required to specify net
    ];
    extraConfig = {
      Container = {
      };
      Container.HealthCmd = "wget -q -O /dev/null http://127.0.0.1:${toString web.containerPort}/health";
      Unit = {
        Requires = ["sops-nix.service"];
        After = ["sops-nix.service"];
      };
    };
  };
  mongo = {
    image = "${scfg.mongo.image}:${scfg.mongo.label}";
    exec = "mongod --noauth";
    network = [net];
    volumes = ["${scfg.dataDir}/mongo:/data/db"];
    extraConfig.Container.HealthCmd = "mongosh --quiet --eval 'db.runCommand({ping:1}).ok' | grep -q 1";
  };
  meili = {
    image = "${scfg.meili.image}:${scfg.meili.label}";
    network = [net];
    environmentFile = [config.sops.templates."librechat.env".path];
    environment = {MEILI_NO_ANALYTICS = "true";};
    volumes = ["${scfg.dataDir}/meili:/meili_data"];
    extraConfig.Container.HealthCmd = "curl -fsS http://127.0.0.1:7700/health || exit 1";
    # Uncomment on version update:
    # exec = lib.concatStringsSep " " [
    #   "meilisearch --experimental-dumpless-upgrade"
    # ];
  };
  searxng = {
    image = "${scfg.searxng.image}:${scfg.searxng.label}";
    network = [net];
    environmentFile = [ config.sops.templates."searxng.env".path ];
    environment.FORCE_OWNERSHIP = "false";
    volumes = [
      "${searxngConfig}:/etc/searxng/settings.yml:ro"
      "${scfg.dataDir}/searxng:/var/cache/searxng:U"
    ];
    extraConfig.Container.HealthCmd = "wget -q --spider http://127.0.0.1:8080/healthz || exit 1";
  };
}
