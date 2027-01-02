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
  webHost = if hostConfig.services.xray.masking.service == name then "|| Host(`www.${hostConfig.domain}`)" else "";
  keepId = u: g: "keep-id:uid=${toString u},gid=${toString g}";
  tessdata = pkgs.tesseract5.override { enableLanguages = scfg.ocrLanguages; };
in {
  main = {
    volumes = [
      "${scfg.dataDir}/data:/usr/src/paperless/data"
      "${scfg.dataDir}/media:/usr/src/paperless/media"
      "${scfg.exportDir}:/usr/src/paperless/export"
      "${scfg.consumeDir}:/usr/src/paperless/consume"
      "${tessdata}/share/tessdata:/usr/share/tesseract-ocr/5/tessdata:ro"
    ];
    network = [
      "revproxy.network"
    ];
    ports = [
      "${hostConfig.mesh.hosts.${hostConfig.hostname}.internalIp}:${toString web.hostPort}:${toString web.containerPort}"
    ];
    labels = {
      "traefik.enable" = "true";
      "traefik.http.routers.paperless.rule" = "Host(`${web.subdomain}.${hostConfig.domain}`) ${webHost}";
      "traefik.docker.network" = "revproxy";
      "traefik.http.routers.paperless.service" = "paperless";
      "traefik.http.services.paperless.loadbalancer.server.port" = "${toString web.containerPort}";
      "traefik.http.routers.paperless.entrypoints" = "websec,websec-exposed";
      "traefik.http.routers.paperless.tls" = "true";
      "traefik.http.routers.paperless.tls.certresolver" = "production";
    };
    environment = {
      PAPERLESS_REDIS = "redis://paperless-redis:6379";
      PAPERLESS_DBHOST = "paperless-db";
      PAPERLESS_DBENGINE = "postgresql";
      PAPERLESS_DBPORT = 5432;
      PAPERLESS_DBNAME = scfg.db.dbName;
      PAPERLESS_DBUSER = scfg.db.dbUser;
      PAPERLESS_DB_OPTIONS = "sslmode=disable";

      PAPERLESS_TIKA_ENABLED = 1;
      PAPERLESS_TIKA_GOTENBERG_ENDPOINT = "http://paperless-gotenberg:3000";
      PAPERLESS_TIKA_ENDPOINT = "http://paperless-tika:9998";

      PAPERLESS_URL = "https://${web.subdomain}.${hostConfig.domain}";
      PAPERLESS_TIME_ZONE = hostConfig.timezone;
      PAPERLESS_OCR_LANGUAGE = lib.concatStringsSep "+" scfg.ocrLanguages;
      # Should not be set: only for rootfull container
      # PAPERLESS_OCR_LANGUAGES = lib.concatStringsSep " " scfg.ocrLanguages;
      # USE_X_FORWARD_HOST = true;
      # USE_X_FORWARD_PORT = true;
      # PAPERLESS_PROXY_SSL_HEADER = ''["HTTP_X_FORWARDED_PROTO", "https"]'';
      PAPERLESS_ACCOUNT_ALLOW_SIGNUPS = false;
      PAPERLESS_FILENAME_FORMAT = ''{{created_year}}/{{correspondent}}/{{document_type}}-{{created_year}}-{{created_month}}-{{correspondent}}-{{tag_list}}'';
      PAPERLESS_TASK_WORKERS = toString 2;
      PAPERLESS_THREADS_PER_WORKER = toString 2;
    };
    environmentFile = [ config.sops.templates."paperless.env".path ];
    extraConfig = {
      Container.HealthCmd = ''curl -fsS http://localhost:${toString web.containerPort}/ -o /dev/null'';
      Container.UserNS = keepId 1000 1000; # for files to stay owned by host; paperless run as uid/gid 1000 by default
      Unit = {
        Requires = ["sops-nix.service" "podman-paperless-db.service" "podman-paperless-redis.service" "podman-paperless-tika.service" "podman-paperless-gotenberg.service"];
        After = ["sops-nix.service" "podman-paperless-db.service" "podman-paperless-redis.service" "podman-paperless-tika.service" "podman-paperless-gotenberg.service"];
      };
    };
  };

  db = {
    image = "${scfg.db.image}:${scfg.db.label}";
    volumes = [
      "${scfg.dataDir}/pgdata:/var/lib/postgresql/data"
    ];
    environment = {
      POSTGRES_DB = scfg.db.dbName;
      POSTGRES_USER = scfg.db.dbUser;
    };
    environmentFile = [ config.sops.templates."paperless-db.env".path ];
    extraConfig = {
      Container.HealthCmd = ''pg_isready -U $POSTGRES_USER -d $POSTGRES_DB'';
      Container.UserNS = keepId 999 999; # maps container user id to host
      Unit = {
        Requires = ["sops-nix.service"];
        After = ["sops-nix.service"];
      };
    };
  };

  redis = {
    image = "${scfg.redis.image}:${scfg.redis.label}";
    volumes = [
      "${scfg.dataDir}/valkey:/data"
    ];
    extraConfig = {
      Container.HealthCmd = ''valkey-cli ping'';
      Container.UserNS = keepId 999 999; # maps container user id to host
    };
  };

  tika = {
    image = "${scfg.tika.image}:${scfg.tika.label}";
    extraConfig = {
      Container.HealthCmd = "/bin/bash -c 'echo > /dev/tcp/127.0.0.1/9998'";
    };
  };

  gotenberg = {
    image = "${scfg.gotenberg.image}:${scfg.gotenberg.label}";
    extraConfig = {
      # The gotenberg chromium route is used to convert .eml files. We do not
      # want to allow external content like tracking pixels or even javascript.
      Container.Exec = "gotenberg --chromium-disable-javascript=true --chromium-allow-list=file:///tmp/.*";
      Container.HealthCmd = ''curl -fsS http://localhost:3000/health'';
      Container.UserNS = keepId 1001 1001; # maps container user id to host
    };
  };


}
