{...}: {
  runtimeUser = "worker";
  image = "docker.io/library/couchdb";
  label = import ./version.nix;
  ip4 = "10.90.0.30";

  backup.exporter.enable = true;

  dataOwner = rec {
    mode = "container";
    uid = 5984;
    gid = uid;
  };
}
