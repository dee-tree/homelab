{name}: {config, ...}: let
  mkPodmanService = import ../../../lib/mk-podman-service.nix;

  service = mkPodmanService {
    inherit name;
    homeExtra = {hostConfig, ...}: {
      systemd.user.tmpfiles.rules = [
        "d /var/log/traefik 0770 - - - -"
      ];
    };
    containers = import ./stack.nix;
  };
in {
  imports = [service];
}
