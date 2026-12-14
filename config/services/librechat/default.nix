{ service, ... }: {
  runtimeUser = "worker";
  type = "image";
  image = "docker.io/librechat/librechat";
  label = import ./version.nix;
  # ip4 = "10.90.0.20";

  # backup.exporter.enable = true;
  backup.exporter.disableWithReason = "TEST";

  endpoints = {
    web = {
      protocol = "http";
      containerPort = 3080;
      hostPort = (import ../ports.nix).${service};
      path = "";

      # probes = {
      #   up-internal = {
      #     via = "overlay";
      #   };
      #   up-external = {via = "public";};
      # };
    };
  };
}
