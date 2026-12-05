{name}: {config, lib, pkgs, ...}: let
  scfg = config.homelab.services.obsidian-livesync;
  mkPodmanService = import ../../../lib/mk-podman-service.nix;

  home = {
    config,
    hostConfig,
    ...
  }: let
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

  config.homelab.services.obsidian-livesync = {
    backup.exporter.sources = [
      scfg.dataDir
    ];
    backup.exporter.preCommand = lib.mkForce "${pkgs.systemd}/bin/systemctl --user --machine=worker@.host stop podman-obsidian-livesync.service";
    backup.exporter.postCommand = lib.mkForce "${pkgs.systemd}/bin/systemctl --user --machine=worker@.host start podman-obsidian-livesync.service";
  };
}
