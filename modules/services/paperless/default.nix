{name}: {
  config,
  lib,
  pkgs,
  ...
}: let
  scfg = config.homelab.services.paperless;
  mkPodmanService = import ../../../lib/mk-podman-service.nix;

  home = {
    config,
    hostConfig,
    lib,
    ...
  }: let
  in {
    home.activation.paperlessDirs = lib.hm.dag.entryBefore ["writeBoundary"] ''
      mkdir -p ${scfg.dataDir}/{data,media,pgdata,valkey}
      mkdir -p ${scfg.exportDir}
      mkdir -p ${scfg.consumeDir}
    '';
    sops.templates."paperless.env".content = ''
      PAPERLESS_DBPASS=${scfg.secrets.db_password.placeholder}
      PAPERLESS_SECRET_KEY=${scfg.secrets.secret_key.placeholder}
    '';
    sops.templates."paperless-db.env".content = ''
      POSTGRES_PASSWORD=${scfg.secrets.db_password.placeholder}
    '';
  };
  username = config.homelab.users.${scfg.runtimeUser}.name;

  service = mkPodmanService {
    inherit name;
    containers = import ./stack.nix;
    homeExtra = home;
    network = true;
  };
in {
  imports = [service];

  config.homelab.services.paperless = {
    backup.exporter.sources = [
      "${scfg.dataDir}/data"
      "${scfg.dataDir}/media"
      "${scfg.dataDir}/pgdata"
      scfg.consumeDir
    ];
    backup.exporter.preCommand = lib.mkForce ''
      /usr/bin/systemctl --user --machine=${username}@.host stop podman-paperless.service podman-paperless-redis.service podman-paperless-db.service
    '';
    backup.exporter.postCommand = lib.mkForce ''
      /usr/bin/systemctl --user --machine=${username}@.host start podman-paperless-db.service podman-paperless-redis.service podman-paperless.service
    '';
  };
}
