{
  fleet,
  hostConfig,
  lib,
  ...
}: let
  # resolve local services via hostname instead of overlay ip
  address = service: hostname:
    if hostname == hostConfig.hostname
    then "${service}"
    else hostConfig.mesh.hosts.${hostname}.internalIp;

  moduleName = chk:
      if chk.type == "tcp" then "tcp_connect"
      else "http_${lib.concatStringsSep "_" (map toString chk.expect.status)}";

  bbPort = 9115;

  relabel = [
    { source_labels = [ "__address__" ]; target_label = "__param_target"; }
    { source_labels = [ "__param_target" ]; target_label = "instance"; }
    { target_label = "__address__"; replacement = "blackbox-exporter:${toString bbPort}"; }
  ];

  enabledServices = cfg: lib.filterAttrs (_: s: s.enable) cfg.services;

  resolveTarget = cfg: endpoint: probe:
    if probe.type == "tcp" then "${hostConfig.mesh.hosts.${cfg.hostname}.internalIp}:${toString endpoint.hostPort}"
    else if probe.via == "public" then "https://${endpoint.subdomain}.${cfg.domain}${endpoint.path}"
    else "${endpoint.protocol}://${hostConfig.mesh.hosts.${cfg.hostname}.internalIp}:${toString endpoint.hostPort}${endpoint.path}";

  specs = lib.concatLists (lib.mapAttrsToList (hname: cfg:
    lib.concatLists (lib.mapAttrsToList (service: scfg:
      lib.concatLists (lib.mapAttrsToList (ename: ep:
        lib.mapAttrsToList (probeName: probe: {
          id       = "${hname}/${service}/${ename}/${probeName}";
          host     = hname;
          inherit service;
          endpoint = ename;
          check    = probeName;
          via      = probe.via;
          # severity = probe.severity;
          interval = probe.interval;
          group    = if scfg.group == null then "" else scfg.group;
          target   = resolveTarget cfg ep probe;
          module   = moduleName probe;
          inherit probe;
        }) ep.probes
      ) scfg.endpoints)
    ) (enabledServices cfg))
  ) fleet);
  specsGroups = lib.groupBy (s: "${s.module}-${s.via}-${s.interval}") specs;

  probeJobs = lib.mapAttrsToList (name: specs: {
      job_name        = "blackbox-${name}";
      metrics_path    = "/probe";
      scrape_interval = (lib.head specs).interval;
      params.module   = [ (lib.head specs).module ];
      static_configs  = map (spec: {
        targets = [ spec.target ];
        labels  = {
          host = spec.host;
          service  = spec.service;
          endpoint = spec.endpoint;
          check    = spec.check;
          probe    = spec.via;
          # severity = spec.severity;
          group    = spec.group;
        };
      # }) (lib.filter (spec: spec.host != hostConfig.hostname || spec.via == "overlay") specs); # TODO: re-enable this
      }) (lib.filter (spec: spec.host == hostConfig.hostname && spec.via == "overlay") specs);
      relabel_configs = relabel;
    }) specsGroups;

  blackboxNodes = lib.filter (name: fleet.${name}.services.blackbox-exporter.enable) (lib.attrNames fleet);
  blackboxTargets =
    lib.map (host: {
      targets = ["${address "blackbox-exporter" host}:${toString bbPort}"];
      labels.host = fleet.${host}.hostname;
    })
    blackboxNodes;
in
  assert (hostConfig.services.blackbox-exporter.enable or false) || throw "Blackbox-exporter should be available for prometheus, otherwise consider rewriting scraping";
  [
    {
      job_name = "blackbox-exporter";
      static_configs = blackboxTargets;
    }
  ] ++ probeJobs
