{config, cfg, scfg, lib, ...}: let
  inherit (lib) mkOption types;
  home = config.users.users.${cfg.users.${scfg.runtimeUser}.name}.home;
in {
  port = mkOption {
    type = types.port;
    default = 3000;
    description = "Internal host http port for grafana";
  };

  stateDir = mkOption {
    type = types.path;
    default = "${home}/data/grafana/state";
    description = "Directory of persistent state data storage";
  };

  adminUsername = mkOption {
    type = types.str;
    description = "Admin username";
  };
  adminPasswordFile = mkOption {
    type = types.path;
    description = "File containing password to admin of grafana";
  };
}
