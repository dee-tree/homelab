{...}: {
  runtimeUser = "monitoring";
  type = "image";
  image = "docker.io/binwiederhier/ntfy";
  label = import ./version.nix;
  # ip4 = "10.90.0.10";
  backup.exporter.disableWithReason = "No persistent storage";
}
