{
  fleet,
  hostConfig,
  config,
  scfg,
  lib,
  pkgs,
  ...
}: let
  yaml = pkgs.formats.yaml {};
  prometheusConfig = yaml.generate "prometheus.yml" (import ./config/prometheus.yml.nix {inherit fleet hostConfig lib;});

  ruleFiles = lib.attrNames (lib.filterAttrs (name: type: type == "regular") (builtins.readDir ./rules));
  ruleGroups = map (name: import (./rules/${name}) {inherit name hostConfig lib;}) ruleFiles;
  rulesFile = yaml.generate "rules.yml" {groups = ruleGroups;};

  # NOTE: checkedRules has to be mounted instead of rulesFile to run checks on rules
  checkedRules = pkgs.runCommand "rules-checked" {
      nativeBuildInputs = [ pkgs.prometheus.cli ];  # provides promtool
    } ''
      promtool check rules --lint=all --lint-fatal ${rulesFile}
      cp ${rulesFile} $out
    '';

in {
  main = {
    volumes = [
      "${prometheusConfig}:/etc/prometheus/prometheus.yml:ro"
      "${checkedRules}:/etc/prometheus/rules.yml:ro"
      "${scfg.dataDir}:/prometheus"
    ];
    network = ["monitoring.network"];
    labels = {
    };
    exec = lib.concatStringsSep " " [
      "--config.file=/etc/prometheus/prometheus.yml"
      "--storage.tsdb.path=/prometheus"
      "--storage.tsdb.retention.time=${scfg.retention}"
      # "--web.external-url=" # TODO: set visible url for prometheus (instead of container hash in alerts). Probably show internal mesh ip or resolved internal hostname
    ];
    extraConfig = {
      Container.User = "0";
      Container.HealthCmd = "wget -q --spider http://127.0.0.1:9090/-/ready";
    };
  };
}
