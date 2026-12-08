{name}: {
  config,
  pkgs,
  ...
}: let
  mkService = import ../../../lib/mk-service.nix;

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

  config.homelab.services.restic = {
    repositories.local = {
      enable = true;
      repository = "/var/lib/restic/local.repo";
      passwordFile = config.homelab.services.restic.secrets.repo_local_password.path;
      maintanance.maintainer = config.homelab.hostname;
    };
  };
}
