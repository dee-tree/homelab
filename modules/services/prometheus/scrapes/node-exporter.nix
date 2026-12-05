{
  hostConfig,
  lib,
  ...
}: let
  internalIp = hostConfig.mesh.hosts.${hostConfig.hostname}.internalIp;
in
  assert (hostConfig.services.node-exporter.enable or false) || throw "Node-exporter should be available for prometheus, otherwise consider rewriting scraping";
  assert (hostConfig.services.alertmanager.enable or false) || throw "Node-exporter should be available for prometheus, otherwise consider rewriting scraping";
  [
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
  ]
  ++ lib.optional hostConfig.services.node-exporter.enable {
    job_name = "node";
    static_configs = [
      {
        targets = ["${internalIp}:${toString hostConfig.services.node-exporter.port}"];
        labels.host = hostConfig.hostname;
      }
    ];
  }
# lib.mapAttrsToList (host: h: {
#   targets = ["${h.address}:${toString h.nodeExporterPort}"];
#   labels = {inherit host;};
# })
# inv.hosts;
