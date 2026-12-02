{ hostConfig, scfg, ... }: {
  http = {
    routers.grafana = {
      rule = "Host(`${hostConfig.services.grafana.subdomain}.${hostConfig.domain}`)";
      entryPoints = [ "websec" "websec-exposed" ];
      service = "grafana";
    };
    services.grafana.loadBalancer.servers = [
      { url = "http://monitoring:3000"; }
    ];
  };
}
