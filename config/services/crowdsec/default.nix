{service, ...}: {
  runtimeUser = "worker";
  type = "image";
  image = "docker.io/crowdsecurity/crowdsec";
  label = import ./version.nix;
  ip4 = "10.90.0.13";
  backup.exporter.disableWithReason = "No persistant structure to backup";

  endpoints = {
    lapi = {
      protocol = "http";
      containerPort = 8080;
      hostPort = (import ../ports.nix).${service}.lapi;
      path = "/v1/health";
    };
    metrics = {
      protocol = "http";
      containerPort = 6060;
      hostPort = (import ../ports.nix).${service}.metrics;
      path = "metrics";
    };
    metrics-firewall-bouncer = {
      protocol = "http";
      hostPort = (import ../ports.nix).${service}.metrics-firewall-bouncer;
      path = "metrics";
    };
  };
}
