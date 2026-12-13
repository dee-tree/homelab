{...}: {
  runtimeUser = "monitoring";
  type = "image";
  image = "quay.io/prometheus/blackbox-exporter";
  label = import ./version.nix;
  # ip4 = "10.90.0.10";
  backup.exporter.disableWithReason = "No need to backup monitoring data";
}
