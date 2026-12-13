{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.homelab;
  scfg = cfg.services.node-exporter;
  internalIp = cfg.mesh.hosts.${cfg.hostname}.internalIp;
  systemdCollectors = [
    "traefik"
    "podman.*"
    "nginx"
    "restic.*"
    "backup.*"
    "wg-quick.*"
    "sshd"
  ];
in lib.mkIf scfg.enable {
  systemd.services.node-exporter = {
    description = "Prometheus Node Exporter of ${cfg.hostname} host";
    wantedBy = ["system-manager.target"];
    after = ["network-online.target"];
    wants = ["network-online.target"];
    serviceConfig = {
      ExecStartPre = "+${pkgs.coreutils}/bin/install -d -m 0777 ${scfg.collectorDir}";
      ExecStart = lib.concatStringsSep " " [
        "${pkgs.prometheus-node-exporter}/bin/node_exporter"
        "--web.listen-address=${internalIp}:${toString scfg.port}"
        "--collector.systemd"
        "--collector.systemd.unit-include='^(${lib.concatStringsSep "|" systemdCollectors})[.].service$$'"
        "--collector.textfile.directory=${scfg.collectorDir}"
        "--no-collector.wifi"
      ];
      User = cfg.users.${scfg.runtimeUser}.name;
      Restart = "on-failure";
      RestartSec = "5s";
      NoNewPrivileges = true;
      ProtectSystem = "strict";
      ProtectHome = true;
      PrivateTmp = true;
    };
  };
}
