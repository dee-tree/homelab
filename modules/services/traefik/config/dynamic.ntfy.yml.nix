{ hostConfig, scfg, ... }: let
  webHost = if hostConfig.services.xray.masking.service == "ntfy" then "|| Host(`www.${hostConfig.domain}`)" else "";
in {
  http = {
    routers.ntfy = {
      rule = "Host(`${hostConfig.services.ntfy.subdomain}.${hostConfig.domain}`) ${webHost}";
      entryPoints = [ "websec" "websec-exposed" ];
      service = "ntfy";
    };
    services.ntfy.loadBalancer.servers = [
      { url = "http://monitoring:2586"; }
    ];
  };
}
