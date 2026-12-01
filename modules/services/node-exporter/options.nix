{config, cfg, scfg, lib, ...}: let
  inherit (lib) mkOption types;
  home = config.users.users.${cfg.users.${scfg.runtimeUser}.name}.home;

in {
  port = mkOption {
    type = types.port;
    default = 9100;
    description = "Host port where node-exporter is listening";
  };
  dataDir = mkOption {
    type = types.path;
    default = "${home}/data/prometheus";
    description = "Path to persistent data on the host";
  };

  retention = mkOption {
    type = types.str;
    default = "90d";
    description = "Retention policy applied to monitoring data";
  };
}
