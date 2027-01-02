{
  config,
  cfg,
  scfg,
  lib,
  secretsSpec,
  ...
}: let
  inherit (lib) mkOption types;
  home = config.users.users.${cfg.users.${scfg.runtimeUser}.name}.home;
in {
  dataDir = mkOption {
    type = types.path;
    default = "${home}/data/paperless";
    description = "Path to persistent data on the host";
  };
  consumeDir = mkOption {
    type = types.path;
    default = "${scfg.dataDir}/consume";
    description = "Path to a directory where paperless imports external documents";
  };
  exportDir = mkOption {
    type = types.path;
    default = "${scfg.dataDir}/export";
    description = "Path to a directory where paperless exports documents on request";
  };

  secrets = lib.mkOption {
    type = types.attrsOf secretsSpec;
    default = {
      db_password = {
        key = "db/password";
      };
      secret_key = {};
    };
  };
}
