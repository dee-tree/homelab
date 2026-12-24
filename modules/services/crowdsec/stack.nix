{
  hostConfig,
  scfg,
  lib,
  pkgs,
  ...
}:
let
  inherit (scfg.endpoints) lapi metrics;
  inherit (hostConfig.mesh.hosts.${hostConfig.hostname}) internalIp;
  acquisition = pkgs.writeText "acquis.yaml" (import ./config/acquis.yaml.nix {inherit lib;});
  configPrometheus = pkgs.writeText "90-prometheus.yaml" (import ./config/config.prometheus.yaml.nix {inherit lib;});

  collections = [
    "crowdsecurity/traefik"
    "crowdsecurity/http-cve"
    "crowdsecurity/whitelist-good-actors"
    "crowdsecurity/iptables"
    "crowdsecurity/linux"
    "crowdsecurity/sshd"
    "crowdsecurity/appsec-virtual-patching"
    "crowdsecurity/appsec-generic-rules"
  ];
in {
  main = {
    ports = [
      "127.0.0.1:${toString lapi.hostPort}:${toString lapi.containerPort}"
      "${internalIp}:${toString metrics.hostPort}:${toString metrics.containerPort}"
    ];
    volumes = [
      "${acquisition}:/etc/crowdsec/acquis.yaml:ro"
      "${configPrometheus}:/etc/crowdsec/config.yaml.d/90-prometheus.yaml:ro"
      "/var/lib/crowdsec/config:/etc/crowdsec:rw"
      "/var/lib/crowdsec/data:/var/lib/crowdsec/data:rw"
      "/var/log:/var/log:ro" # traefik and system logs for access analysis
    ];
    network = [
      "revproxy.network"
    ];
    environment = {
      COLLECTIONS = lib.concatStringsSep " " collections;
    };
    extraConfig = {
      Container.GroupAdd = "keep-groups"; # preserve adm group for syslogs access
      Container.HealthCmd = "cscli lapi status";
    };
  };
}
