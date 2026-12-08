{ hostConfig, scfg, ... }:
let
webHost = if hostConfig.services.xray.masking.service == "grafana" then "|| Host(`www.${hostConfig.domain}`)" else "";
in
{
  http = {
    routers.grafana = {
      rule = "Host(`${hostConfig.services.grafana.subdomain}.${hostConfig.domain}`) ${webHost}";
      entryPoints = [ "websec" "websec-exposed" ];
      service = "grafana";
    };
    services.grafana.loadBalancer.servers = [
      { url = "http://monitoring:3000"; }
    ];
  };
}
