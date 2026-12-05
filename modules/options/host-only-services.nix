{
  config,
  lib,
  ...
}: let
  inherit (lib) mkOption mkEnableOption types;
  services = builtins.attrNames (
    lib.filterAttrs (_: type: type == "directory") (builtins.readDir ../services)
  );
  cfg = config.homelab;
in {
  options.homelab.services = lib.genAttrs services (
    service: let
      scfg = cfg.services.${service};
      secretsSpec = import ./secrets-spec.nix {
        inherit config scfg lib service;
        runtimeUser = scfg.runtimeUser;
      };
    in
      import ../services/${service}/options.nix
      {
        inherit config cfg scfg lib service secretsSpec;
      }
  );
}
