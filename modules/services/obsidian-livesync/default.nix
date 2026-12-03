{name}: {...}: let
  mkPodmanService = import ../../../lib/mk-podman-service.nix;

  home = {
    config,
    hostConfig,
    ...
  }: let
    scfg = hostConfig.services.obsidian-livesync;
  in {
    sops.templates."obsidian-livesync.env".content = ''
      COUCHDB_USER=${scfg.secrets.couchdb_user.placeholder}
      COUCHDB_PASSWORD=${scfg.secrets.couchdb_password.placeholder}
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
