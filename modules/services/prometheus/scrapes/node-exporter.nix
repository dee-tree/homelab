{
  fleet,
  hostConfig,
  lib,
  ...
}: let
  internalIp = hostConfig.mesh.hosts.${hostConfig.hostname}.internalIp;

  exporterNodes = lib.filter (name: fleet.${name}.services.node-exporter.enable) (lib.attrNames fleet);
  exporterTargets =
    lib.map (host: {
      targets = ["${hostConfig.mesh.hosts.${host}.internalIp}:${toString hostConfig.services.node-exporter.port}"];
      labels.host = fleet.${host}.hostname;
    })
    exporterNodes;
in
  assert (hostConfig.services.node-exporter.enable or false) || throw "Node-exporter should be available for prometheus, otherwise consider rewriting scraping";
  assert (hostConfig.services.alertmanager.enable or false) || throw "Node-exporter should be available for prometheus, otherwise consider rewriting scraping"; [
    {
      job_name = "prometheus";
      static_configs = [
        {
          targets = ["prometheus:9090"];
          labels.host = hostConfig.hostname;
        }
      ];
    }
    {
      job_name = "alertmanager";
      static_configs = [
        {
          targets = ["alertmanager:9093"];
          labels.host = hostConfig.hostname;
        }
      ];
    }
    {
      job_name = "node";
      static_configs = exporterTargets;
    }
  ]
