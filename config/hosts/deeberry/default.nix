{lib, ...}: let
in {
  enable = true;
  system = "aarch64-linux";
  wan = "eth0"; # get interfaces: `ip -br addr`
  services.nginx.enable = true;
  services.xray.enable = true;
  services.traefik.enable = true;
  services.crowdsec.enable = true;
  services.wireguard.enable = true;

  services.restic.enable = true;

  services.paperless.enable = true;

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
