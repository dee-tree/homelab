{ service, ... }: {
  runtimeUser = "worker";
  type = "image";
  image = "ghcr.io/kozea/radicale";
  label = import ./version.nix;
  ip4 = "10.90.0.20";

  backup.exporter.enable = true;

  endpoints = {
    web = {
      protocol = "http";
      containerPort = 80;
      hostPort = (import ../ports.nix).${service};
      path = "";

      probes = {
        up-internal = {
          via = "overlay";
        };
        up-external = {via = "public";};
      };
    };
  };
}
