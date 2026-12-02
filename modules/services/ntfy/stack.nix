{
  hostConfig,
  config,
  scfg,
  lib,
  pkgs,
  ...
}: let
  yaml = pkgs.formats.yaml {};
  ntfyConfig = yaml.generate "server.yml" (import ./config/server.yml.nix {inherit hostConfig scfg lib;});
  internalIp = hostConfig.mesh.hosts.${hostConfig.hostname}.internalIp;
in {
  main = {
    volumes = [
      "${ntfyConfig}:/etc/ntfy/server.yml:ro"
      "${scfg.stateDir}:/var/lib/ntfy"
    ];
    ports = ["${internalIp}:2586:2586"];
    network = ["monitoring.network"];
    labels = {
    };
    exec = "serve";
    extraConfig = {
      Container.HealthCmd = ''wget -q --tries=1 http://localhost:2586/v1/health -O - | grep -Eq '"healthy"[[:space:]]*:[[:space:]]*true' || exit 1'';
      Container.EnvironmentFile = config.sops.templates."ntfy.env".path;
      Unit = {
        Requires = ["sops-nix.service"];
        After = ["sops-nix.service"];
      };
    };
  };
}
