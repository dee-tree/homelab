{name}: {config, pkgs, ...}: let
  mkService = import ../../../lib/mk-service.nix;

  service = mkService {
    inherit name;
    home = {
      hostConfig,
      lib,
      pkgs,
      ...
    }: {
      imports = [ ./backup.nix ./restore.nix ];
    };
  };
in {
  imports = [service];

  config.homelab.services.restic = {
    repositories.dummy = {
      enable = true;
      repository = "/tmp/homelab/restic/dummy";
      passwordFile = "${(pkgs.writeText "restic-dummy-password" "12345")}";
    };

    repositories.testy = {
      enable = true;
      repository = "/tmp/homelab/restic/testy";
      passwordFile = "${(pkgs.writeText "restic-testy-password" "12345")}";
    };
  };
}
