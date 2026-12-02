{config, cfg, scfg, lib, ...}: let
  inherit (lib) mkOption types;
  home = config.users.users.${cfg.users.${scfg.runtimeUser}.name}.home;
in {
  stateDir = mkOption {
    type = types.path;
    default = "${home}/data/alertmanager/state";
    description = "Directory of persistent state data storage";
  };
}
