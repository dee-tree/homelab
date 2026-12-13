# Fleet config for homelab.
# No host-dependent values (no `config.sops`, no `config.home-manager`)
# `config` with other values from fleet should be OK though
{ privateConfig, hostType }:
{
  config,
  lib,
  ...
}: let
  hostnames = builtins.attrNames (
    lib.filterAttrs (_: type: type == "directory") (builtins.readDir ./hosts)
  );
  services = builtins.attrNames (
    lib.filterAttrs (_: type: type == "directory") (builtins.readDir ./services)
  );
  mkHostConfig = host: lib.mkMerge[
    {
    services = lib.genAttrs services (
      service:
        import ./services/${service} {
          inherit config lib service;
        }
    );
    mesh = import ./mesh.nix;
  }
  privateConfig.${host}
];
in {
  imports = [ ./hosts ];
  config.homelab = lib.genAttrs hostnames mkHostConfig;
}
