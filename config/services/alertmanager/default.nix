{ service, ... }: {
  runtimeUser = "monitoring";
  type = "image";
  image = "docker.io/prom/alertmanager";
  label = import ./version.nix;
  # ip4 = "10.90.0.10";
  backup.exporter.disableWithReason = "No persistent data in alertmanager";

  endpoints = {
    web = {
      protocol = "http";
      containerPort = 9093;
      hostPort = (import ../ports.nix).${service};
      path = "";
    };
  };
}
