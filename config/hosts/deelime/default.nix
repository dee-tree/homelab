{lib, ...}: let
in {
  enable = true;
  system = "x86_64-linux";
  wan = "ens3";
  services.nginx.enable = false;
  services.xray.enable = false;
  services.traefik.enable = false;
  services.crowdsec.enable = false;
  services.wireguard.enable = false;

  services.restic.disableWithReason = "No persistent data on host";

  services.prometheus.enable = false;
  services.node-exporter.enable = false;
  services.blackbox-exporter.enable = false;
  services.ntfy.enable = false;
  services.alertmanager.enable = false;
  services.grafana.enable = false;

  users.worker.name = "worker";
  users.backup.name = "homelab-backup";
  users.monitoring.name = "monitoring";
}
