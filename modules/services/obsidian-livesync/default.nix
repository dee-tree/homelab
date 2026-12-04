{name}: {config, lib, pkgs, ...}: let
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
  scfg = config.homelab.services.obsidian-livesync;
in {
  imports = [service];

  config = lib.mkMerge [
    {
      homelab.services.obsidian-livesync = {
        backup.exporter.sources = [
          scfg.dataDir
        ];
        backup.exporter.preCommand = "${pkgs.systemd}/bin/systemctl --user --machine=worker@.host stop podman-obsidian-livesync.service";
        backup.exporter.postCommand = "${pkgs.systemd}/bin/systemctl --user --machine=worker@.host start podman-obsidian-livesync.service";
      };
    }
    (lib.mkIf scfg.enable {
      
    })
  ];
  
  # config = lib.mkIf scfg.enable {
  # };

}
