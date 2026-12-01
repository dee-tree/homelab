{name}: {...}: let
  mkPodmanService = import ../../../lib/mk-podman-service.nix;

  service = mkPodmanService {
    inherit name;
    containers = import ./stack.nix;
    homeExtra = {...}: {
    };
  };
in {
  imports = [service];
}
