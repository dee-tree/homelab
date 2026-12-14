{lib, ...}: let
in {
  enable = true;
  system = "x86_64-linux";
  wan = "eth0";
  services.nginx.enable = true;
  services.xray.enable = true;
  services.traefik.enable = true;
  services.crowdsec.enable = true;

  services.restic.enable = true;
  services.wireguard.enable = true;
  # services.prometheus.enable = true;
  services.node-exporter.enable = true;
  # services.ntfy.enable = true;
  # services.grafana.enable = true;
  # services.alertmanager.enable = true;

  services.radicale.enable = true;
  services.obsidian-livesync.enable = true;
  services.librechat.enable = true;

  users.worker.name = "worker";
  users.backup.name = "homelab-backup";
  users.monitoring.name = "monitoring";
}
