{config, cfg, scfg, lib, ...}: let
  inherit (lib) mkOption types;
  home = config.users.users.${cfg.users.${scfg.runtimeUser}.name}.home;
in {
  # port = mkOption {
  #   type = types.port;
  #   default = 3000;
  #   description = "Internal host http port for alertmanager";
  # };

  stateDir = mkOption {
    type = types.path;
    default = "${home}/alertmanager/state";
    description = "Directory of persistent state data storage";
  };
}
