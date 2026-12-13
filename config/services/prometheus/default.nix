{ service, ... }: {
  runtimeUser = "monitoring";
  type = "image";
  image = "docker.io/prom/prometheus";
  label = import ./version.nix;
  # ip4 = "10.90.0.10";
  backup.exporter.disableWithReason = "No need to backup monitoring data";

  endpoints = {
    web = {
      protocol = "http";
      containerPort = 9090;
      hostPort = (import ../ports.nix).${service};
      path = "";
    };
  };
}
