{name}: { config, ... }: let
  scfg = config.homelab.services.${name};
  mkPodmanService = import ../../../lib/mk-podman-service.nix;

  service = mkPodmanService {
    inherit name;
    containers = import ./stack.nix;
    network = true;
    homeExtra = {hostConfig, lib, ...}: {
      home.activation.createGrafanaDir = lib.hm.dag.entryBefore [ "reloadSystemd" ] ''
        mkdir -p ${hostConfig.services.grafana.stateDir}
        mkdir -p ${hostConfig.services.grafana.dbDir}
      '';

      # To generate it:
      # `nix run nixpkgs#openssl -- rand -hex 24`
      sops.templates."postgres.env".content = ''
        POSTGRES_PASSWORD=${scfg.secrets.postgres_password.placeholder};
        GF_DATABASE_PASSWORD=${scfg.secrets.postgres_password.placeholder};
      '';
    };
    systemImports = [ ./firewall.nix ];
  };
in {
  imports = [service];
}
