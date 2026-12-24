{
  fleet,
  hostConfig,
  lib,
  ...
}: let
  address = service: hostname: hostConfig.mesh.hosts.${hostname}.internalIp;

  crowdsecNodes = lib.filter (name: fleet.${name}.services.crowdsec.enable) (lib.attrNames fleet);
  crowdsecTargets =
    lib.map (host: {
      targets = ["${address "crowdsec" host}:${toString hostConfig.services.crowdsec.endpoints.metrics.hostPort}"];
      labels.host = fleet.${host}.hostname;
    })
    crowdsecNodes;
    
    fwBouncerTargets =
      lib.map (host: {
        targets = ["${address "crowdsec" host}:${toString hostConfig.services.crowdsec.endpoints.metrics-firewall-bouncer.hostPort}"];
        labels.host = fleet.${host}.hostname;
      })
      crowdsecNodes;
in
  [
    {
      job_name = "crowdsec";
      static_configs = crowdsecTargets;
    }
    {
      job_name = "crowdsec-firewall-bouncer";
      static_configs = fwBouncerTargets;
    }
  ]
