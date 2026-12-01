{ cfg, lib, ... }:
{
  job_name = "node";
  static_configs =
    lib.mapAttrsToList (host: h: {
      targets = ["${h.address}:${toString h.nodeExporterPort}"];
      labels = {inherit host;};
    })
    inv.hosts;
}
