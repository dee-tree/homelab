{service, ... }: {
  runtimeUser = "worker";
  type = "image";
  image = "ghcr.io/paperless-ngx/paperless-ngx";
  label = import ./version.nix;
  # ip4 = "10.90.0.30";

  db = {
    image = "docker.io/library/postgres";
    label = import ./version-db.nix;
  };
  redis = {
    image = "docker.io/valkey/valkey";
    label = import ./version-redis.nix;
  };
  tika = {
    image = "docker.io/apache/tika";
    label = import ./version-tika.nix;
  };
  gotenberg = {
    image = "docker.io/gotenberg/gotenberg";
    label = import ./version-gotenberg.nix;
  };

  backup.exporter.enable = true;

  # dataOwner = rec {
  #   mode = "runtime";
  #   uid = 1000;
  #   gid = uid;
  # };

  endpoints = {
    web = {
      protocol = "http";
      containerPort = 8000;
      hostPort = (import ../ports.nix).${service};
      # path = "/_up";

      # probes = {
      #   up-internal = {
      #     via = "overlay";
      #     expect.status = [ "2xx" "401" ]; # "Authentication required" but it's still a valid probe
      #   };
      #   up-external = {
      #     via = "public";
      #     expect.status = [ "2xx" "401" ]; # "Authentication required" but it's still a valid probe
      #   };
      # };
    };
  };
}
