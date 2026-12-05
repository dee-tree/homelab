{...}: {
  runtimeUser = "worker";
  image = "ghcr.io/kozea/radicale";
  label = import ./version.nix;
  ip4 = "10.90.0.20";

  backup.exporter.enable = true;
}
