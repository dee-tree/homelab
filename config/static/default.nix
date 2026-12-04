{
  config,
  lib,
  ...
}: let
  # cfg = config.homelab;
  hostnames = builtins.attrNames (
    lib.filterAttrs (_: type: type == "directory") (builtins.readDir ./hosts)
  );
  services = builtins.attrNames (
    lib.filterAttrs (_: type: type == "directory") (builtins.readDir ./services)
  );
  mkHostConfig = host:
    {
      imports = lib.optional (builtins.pathExists ./hosts/${host}) ./hosts/${host};
    }
    // {
      services = lib.genAttrs services (
        service:
          import ./services/${service} {
            inherit config lib;
            # inherit scfg;
            # scfg = cfg.services.${service};
          }
      );
      mesh = import ./mesh.nix;
    };
in {
  homelab = lib.genAttrs hostnames mkHostConfig;
}
