{
  hostConfig,
  config,
  scfg,
  lib,
  pkgs,
  ...
}: let
  yaml = pkgs.formats.yaml {};
  alertManagerConfig = yaml.generate "alertmanager.yml" (import ./config/alertmanager.yml.nix {inherit config hostConfig lib;});
  ntfyTokenFile = hostConfig.services.ntfy.secrets.alertmanager_token.path;
in {
  main = {
    volumes = [
      "${alertManagerConfig}:/etc/alertmanager/alertmanager.yml:ro"
      "${ntfyTokenFile}:/secrets/ntfy-token:ro"
      "${scfg.stateDir}:/alertmanager:U"
    ];
    network = ["monitoring.network"];
    labels = {
    };
    exec = lib.concatStringsSep " " [
      "--config.file=/etc/alertmanager/alertmanager.yml"
      "--storage.path=/alertmanager"
    ];
    extraConfig = {
      Container.HealthCmd = "wget -q --spider http://127.0.0.1:9093/-/ready || exit 1";
      Unit = {
        Requires = ["sops-nix.service"];
        After = ["sops-nix.service"];
      };
    };
  };
}
