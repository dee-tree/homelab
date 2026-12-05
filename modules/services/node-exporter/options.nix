{config, cfg, scfg, lib, ...}: let
  inherit (lib) mkOption types;
in {
  # TODO: consider moving to fleet?
  port = mkOption {
    type = types.port;
    default = 9100;
    description = "Host port where node-exporter is listening";
  };
  collectorDir = mkOption {
    type = types.path;
    default = "/var/lib/node-exporter/collector";
    description = "Path to directory of textfile collector";
  };
}
