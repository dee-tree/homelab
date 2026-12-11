{name}: {
  config,
  cfg,
  lib,
  pkgs,
  ...
}: let
  scfg = config.homelab.services.${name};
  mkService = import ../../../lib/mk-service.nix;
  username = user: config.homelab.users.${user}.name;

  service = mkService {
    inherit name;
    home = {
      hostConfig,
      lib,
      pkgs,
      ...
    }: {
      imports = [./backup.nix ./restore.nix];
    };
  };
in {
  imports = [service];

  config.systemd.tmpfiles.rules = [
    "d ${scfg.exportRoot} 0700 ${username scfg.runtimeUser} ${username scfg.runtimeUser} - -"
  ] ++ lib.optional scfg.repositories.local.enable
      "d ${scfg.repositories.local.repository} 0700 ${username scfg.runtimeUser} ${username scfg.runtimeUser} - -"
    ++ lib.optional scfg.repositories.dummy.enable
      "d ${scfg.repositories.dummy.repository} 0700 ${username scfg.runtimeUser} ${username scfg.runtimeUser} - -";

  config.homelab.services.restic = {
    repositories.local = {
      enable = true;
      repository = "/var/lib/restic/local.repo";
      passwordFile = config.homelab.services.restic.secrets.repo_local_password.path;
      maintanance.maintainer = config.homelab.hostname; # Local host is a maintainer
    };
  };
}
