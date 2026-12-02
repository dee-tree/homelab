{ lib, ... }:
let
  defaultSystem = "x86_64-linux";
in
{
  nixpkgs.hostPlatform = lib.mkDefault defaultSystem;

  homelab = {
    enable = true;
    wan = "ens3";
    services.nginx.enable = true;
    services.xray.enable = true;
    services.traefik.enable = true;
    services.crowdsec.enable = true;
    # services.radicale.enable = true; # TODO: remove radicale from deelime
    services.restic.enable = true;
    services.obsidian-livesync.enable = true;
    services.wireguard.enable = true;
    services.prometheus.enable = true;
    services.node-exporter.enable = true;
    services.ntfy.enable = true;
    services.alertmanager.enable = true;
    services.grafana.enable = true;

    users.worker.name = "worker";
    users.backup.name = "homelab-backup";
    users.monitoring.name = "monitoring";
  };
}
