{lib, ...}: let
in {
  enable = true;
  system = "x86_64-linux";
  wan = "ens3";
  services.nginx.enable = true;
  services.xray.enable = true;
  services.traefik.enable = true;
  services.crowdsec.enable = true;
  services.wireguard.enable = true;

  services.restic.disableWithReason = "No persistent data on host";

  services.prometheus.enable = true;
  services.node-exporter.enable = true;
  services.blackbox-exporter.enable = true;
  services.ntfy.enable = true;
  services.alertmanager.enable = true;
  services.grafana.enable = true;

  users.worker.name = "worker";
  users.backup.name = "homelab-backup";
  users.monitoring.name = "monitoring";
}
