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
  stateDir = mkOption {
    type = types.path;
    default = "${home}/data/grafana/state";
    description = "Directory of persistent state data storage";
  };

  dbDir = mkOption {
    type = types.path;
    default = "${home}/data/grafana/pgdata";
    description = "Directory of persistent state data storage";
  };

  secrets = lib.mkOption {
    type = types.attrsOf secretsSpec;
    default = {
      admin_password = {
        mode = "0444"; # grafana container with different UID should be able to read it
      };
      postgres_password = {};
    };
  };
}
