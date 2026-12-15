{name}: {
  config,
  lib,
  pkgs,
  ...
}: let
  scfg = config.homelab.services.${name};
  mkPodmanService = import ../../../lib/mk-podman-service.nix;

  home = {
    hostConfig,
    lib,
    pkgs,
    ...
  }: {
    # TODO: looks like it's not required
    services.podman.networks.librechat = {
      driver = "bridge";
    };
    home.activation.librechatDirs = lib.hm.dag.entryBefore ["writeBoundary"] ''
      mkdir -p ${scfg.dataDir}/{mongo,meili,searxng,uploads,images}
    '';
    systemd.user.tmpfiles.rules = [
      "d ${scfg.dataDir} 0700 - - - -"
    ];
    sops.templates."librechat.env".content = ''
      CREDS_KEY=${scfg.secrets.creds_key.placeholder}
      CREDS_IV=${scfg.secrets.creds_iv.placeholder}
      JWT_SECRET=${scfg.secrets.jwt_secret.placeholder}
      JWT_REFRESH_SECRET=${scfg.secrets.jwt_refresh_secret.placeholder}
      MEILI_MASTER_KEY=${scfg.secrets.meili_master_key.placeholder}
      OPENROUTER_API_KEY=${scfg.secrets.openrouter_api_key.placeholder}
      KEENABLE_API_KEY=${scfg.secrets.keenable_api_key.placeholder}
    '';

    sops.templates."searxng.env".content = ''
      SEARXNG_SECRET=${scfg.secrets.searxng_secret.placeholder};
    '';
  };

  service = mkPodmanService {
    inherit name;
    containers = import ./stack.nix;
    homeExtra = home;
  };
in {
  imports = [service];

}
