{ hostConfig, scfg, ... }: {
  http = {
    routers.ntfy = {
      rule = "Host(`${hostConfig.services.ntfy.subdomain}.${hostConfig.domain}`)";
      entryPoints = [ "websec" "websec-exposed" ];
      service = "ntfy";
    };
    services.ntfy.loadBalancer.servers = [
      { url = "http://monitoring:2586"; }
    ];
  };
}
