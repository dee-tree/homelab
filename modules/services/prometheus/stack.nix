{
  hostConfig,
  config,
  scfg,
  lib,
  pkgs,
  ...
}: let
  yaml = pkgs.format.yaml {};
  prometheusConfig = yaml "prometheus.yml" (import ./config/prometheus.yml.nix {inherit hostConfig lib;});

  ruleFiles = lib.attrNames (lib.filterAttrs (name: type: type == "regular") (builtins.readDir ./rules));
  ruleGroups = map (name: import (./${name}) {inherit name;}) ruleFiles;
  rulesFile = yaml.generate "rules.yml" {groups = ruleGroups;};
in {
  main = {
    volumes = [
      "${prometheusConfig}:/etc/prometheus/prometheus.yml:ro"
      "${rulesFile}:/etc/prometheus/rules.yml:ro"
      "${scfg.dataDir}:/prometheus"
    ];
    network = ["monitoring.network"];
    labels = {
    };
    exec = lib.concatStringsSep " " [
      "--config.file=/etc/prometheus/prometheus.yml"
      "--storage.tsdb.path=/prometheus"
      "--storage.tsdb.retention.time=${scfg.retention}"
    ];
    extraConfig = {
      Container.User = "0";
      Container.HealthCmd = "wget -q --spider http://127.0.0.1:9090/-/ready";
      Unit = {
        # Requires = ["sops-nix.service"];
        # After = ["sops-nix.service"];
      };
    };
  };
}
