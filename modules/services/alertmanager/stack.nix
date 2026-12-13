{
  hostConfig,
  config,
  scfg,
  lib,
  pkgs,
  ...
}: let
  inherit (scfg.endpoints) web;
  yaml = pkgs.formats.yaml {};
  alertManagerConfig = yaml.generate "alertmanager.yml" (import ./config/alertmanager.yml.nix {inherit config hostConfig lib;});
  ntfyTokenFile = hostConfig.services.ntfy.secrets.alertmanager_token.path;

  # NOTE: checkedAlertmanagerConfig has to be mounted instead of rulesFile to run checks on rules
  checkedAlertmanagerConfig = pkgs.runCommand "alertmanager-checked" {
      nativeBuildInputs = [ pkgs.prometheus-alertmanager ];  # provides amtool
    } ''
      amtool check-config ${alertManagerConfig}
      cp ${alertManagerConfig} $out
    '';
in {
  main = {
    volumes = [
      "${checkedAlertmanagerConfig}:/etc/alertmanager/alertmanager.yml:ro"
      "${ntfyTokenFile}:/secrets/ntfy-token:ro"
      "${scfg.stateDir}:/alertmanager:U"
    ];
    network = ["monitoring.network"];
    ports = [
      "${hostConfig.mesh.hosts.${hostConfig.hostname}.internalIp}:${toString web.hostPort}:${toString web.containerPort}"
    ];
    exec = lib.concatStringsSep " " [
      "--config.file=/etc/alertmanager/alertmanager.yml"
      "--storage.path=/alertmanager"
      "--web.external-url=http://${hostConfig.mesh.hosts.${hostConfig.hostname}.internalIp}:${toString web.hostPort}"
    ];
    extraConfig = {
      Container.HealthCmd = "wget -q --spider http://127.0.0.1:${toString web.containerPort}/-/ready || exit 1";
      Unit = {
        Requires = ["sops-nix.service"];
        After = ["sops-nix.service"];
      };
    };
  };
}
