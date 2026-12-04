{...}: {
  runtimeUser = "monitoring";
  image = "docker.io/grafana/grafana-enterprise";
  label = import ./version.nix;
  # ip4 = "10.90.0.10";
  backup.exporter.disableWithReason = "No need to backup monitoring data. Or probably backup configs?...";
}
