{ service, ... }: {
  runtimeUser = "monitoring";
  type = "image";
  group = "monitoring";
  image = "docker.io/grafana/grafana-enterprise";
  label = import ./version.nix;
  # ip4 = "10.90.0.10";
  backup.exporter.disableWithReason = "No need to backup monitoring data. Or probably backup configs?...";

  postgres = {
    image = "docker.io/library/postgres";
    label = import ./version-postgres.nix;
  };

  endpoints = {
    web = {
      protocol = "http";
      containerPort = 3000;
      hostPort = (import ../ports.nix).${service};
      path = "/api/health";

      probes = {
        up-internal = {
          via = "overlay";
        };
        up-external = {via = "public";};
      };
    };
  };
}
