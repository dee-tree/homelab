{
  fleet,
  hostConfig,
  lib,
  ...
}: let
  address = service: hostname: hostConfig.mesh.hosts.${hostname}.internalIp;

  exporterNodes = lib.filter (name: fleet.${name}.services.node-exporter.enable) (lib.attrNames fleet);
  exporterTargets =
    lib.map (host: {
      targets = ["${address "node-exporter" host}:${toString hostConfig.services.node-exporter.port}"];
      labels.host = fleet.${host}.hostname;
    })
    exporterNodes;
in
  assert (hostConfig.services.node-exporter.enable or false) || throw "Node-exporter should be available for prometheus, otherwise consider rewriting scraping";
  [
    {
      job_name = "node";
      static_configs = exporterTargets;
    }
  ]
