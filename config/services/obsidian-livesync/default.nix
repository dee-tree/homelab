{service, ... }: {
  runtimeUser = "worker";
  type = "image";
  image = "docker.io/library/couchdb";
  label = import ./version.nix;
  ip4 = "10.90.0.30";

  backup.exporter.enable = true;

  dataOwner = rec {
    mode = "container";
    uid = 5984;
    gid = uid;
  };

  endpoints = {
    web = {
      protocol = "http";
      containerPort = 5984;
      hostPort = (import ../ports.nix).${service};
      path = "/_up";

      probes = {
        up-internal = {
          via = "overlay";
          expect.status = [ "2xx" "401" ]; # "Authentication required" but it's still a valid probe
        };
        up-external = {
          via = "public";
          expect.status = [ "2xx" "401" ]; # "Authentication required" but it's still a valid probe
        };
      };
    };
  };
}
