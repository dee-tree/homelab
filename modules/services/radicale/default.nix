{name}: {config, lib, pkgs, ...}: let
  scfg = config.homelab.services.${name};
  mkPodmanService = import ../../../lib/mk-podman-service.nix;

  home = {
    hostConfig,
    lib,
    pkgs,
    ...
  }: {
    home.activation.radicaleData = lib.hm.dag.entryAfter ["writeBoundary"] ''
      run ${pkgs.coreutils}/bin/mkdir -p ${lib.escapeShellArg scfg.dataDir}
      run ${pkgs.coreutils}/bin/chmod 0700 ${lib.escapeShellArg scfg.dataDir}
    '';

    systemd.user.tmpfiles.rules = [
      "d ${scfg.dataDir} 0700 - - - -"
    ];
  };

  service = mkPodmanService {
    inherit name;
    containers = import ./stack.nix;
    homeExtra = home;
  };
in {
  imports = [service];

  config.homelab.services.radicale = {
    backup.exporter.sources = [
      scfg.dataDir
    ];
    backup.exporter.preCommand = lib.mkForce "${pkgs.systemd}/bin/systemctl --user --machine=worker@.host stop podman-radicale.service";
    backup.exporter.postCommand = lib.mkForce "${pkgs.systemd}/bin/systemctl --user --machine=worker@.host start podman-radicale.service";
  };
}
