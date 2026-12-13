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
  blackboxConfig = yaml.generate "blackbox.yml" (import ./config/blackbox.yml.nix {inherit fleet hostConfig lib;});

  # NOTE: blackboxConfigChecked has to be mounted instead of blackboxConfig to run checks on config
  blackboxConfigChecked =
    pkgs.runCommand "blackbox-checked"
    {nativeBuildInputs = [pkgs.prometheus-blackbox-exporter];}
    ''
      blackbox_exporter --config.check --config.file=${blackboxConfig}
      cp ${blackboxConfig} $out
    '';
in {
  main = {
    volumes = [
      "${blackboxConfigChecked}:/etc/blackbox_exporter/config.yml:ro"
    ];
    network = ["monitoring.network"];
    labels = {
    };
    exec = lib.concatStringsSep " " [
      "--config.file=/etc/blackbox_exporter/config.yml"
    ];
    extraConfig = {
      Container.User = "0";
      Container.HealthCmd = "wget -q --spider http://localhost:9115/-/healthy";
    };
  };
}
