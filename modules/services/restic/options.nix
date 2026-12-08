{ config, lib, secretsSpec, ... }:
let
  inherit (lib) mkOption types mkEnableOption;
in
{
  exportRoot = mkOption {
      type = types.path;
      default = "/var/lib/backup-export";
      description = "Directory for staging backups";
  };
  restore = {
    stagingRoot = mkOption {
        type = types.path;
        default = "${config.users.users.homelab-backup.home}/.local/state/backup-restore";
        description = "Directory for staging backups during restoration process";
    };
    rollbackRoot = mkOption {
      type = types.path;
      default = "/var/lib/backup-restore-rollback";
      description = "Storage for data preserved before backup restoration apply";
    };
  };

  secrets = lib.mkOption {
    type = types.attrsOf secretsSpec;
    default = {
      repo_local_password = {};
    };
  };

}
