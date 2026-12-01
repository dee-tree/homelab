{
  cfg,
  scfg,
  lib,
  pkgs,
}: let
  systemdCollectors = [
    "traefik"
    "nginx"
    "restic.*"
    "backup.*"
    "wg-quick.*"
    "sshd"
  ];
in {
  systemd.services.node-exporter = {
    description = "Prometheus Node Exporter of ${cfg.hostname} host";
    wantedBy = ["system-manager.target"];
    after = ["network-online.target"];
    wants = ["network-online.target"];
    serviceConfig = {
      # ExecStartPre = "+${pkgs.coreutils}/bin/install -d -m 0755 ${textfileDir}";
      ExecStart = lib.concatStringsSep " " [
        "${pkgs.prometheus-node-exporter}/bin/node_exporter"
        # "--web.listen-address=${scfg.internalIp}:${toString scfg.port}"
        "--web.listen-address=${toString scfg.port}"
        "--collector.systemd"
        "--collector.systemd.unit-include='^(${lib.concatStringsSep "|" systemdCollectors})\\.service$'"
        # "--collector.textfile.directory=${textfileDir}"
        "--no-collector.wifi"
      ];
      DynamicUser = true;
      Restart = "on-failure";
      RestartSec = "5s";
      NoNewPrivileges = true;
      ProtectSystem = "strict";
      ProtectHome = true;
      PrivateTmp = true;
    };
  };
}
