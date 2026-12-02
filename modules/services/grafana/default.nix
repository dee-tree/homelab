{name}: {...}: let
  mkPodmanService = import ../../../lib/mk-podman-service.nix;

  service = mkPodmanService {
    inherit name;
    containers = import ./stack.nix;
    homeExtra = {hostConfig, lib, ...}: {
      home.activation.createGrafanaDir = lib.hm.dag.entryBefore [ "reloadSystemd" ] ''
        mkdir -p ${hostConfig.services.grafana.stateDir}
      '';
    };
    systemImports = [ ./firewall.nix ];
  };
in {
  imports = [service];
}
