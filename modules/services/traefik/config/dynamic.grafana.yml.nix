{ hostConfig, scfg, ... }:
let
webHost = if hostConfig.services.xray.masking.service == "grafana" then "|| Host(`www.${hostConfig.domain}`)" else "";
inherit (hostConfig.services.grafana.endpoints) web;
in
{
  http = {
    routers.grafana = {
      rule = "Host(`${web.subdomain}.${hostConfig.domain}`) ${webHost}";
      entryPoints = [ "websec" "websec-exposed" ];
      service = "grafana";
    };
    services.grafana.loadBalancer.servers = [
      { url = "http://monitoring:${toString web.hostPort}"; }
    ];
  };
}
