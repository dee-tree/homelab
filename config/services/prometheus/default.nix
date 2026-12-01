{...}: {
  # runtimeUser = "worker";
  # TODO: decide which user should run
  image = "";
  label = import ./version.nix;
  # ip4 = "10.90.0.10";
  backup.exporter.disableWithReason = "No need to backup monitoring data";
}
