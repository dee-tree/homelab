# Fleet config for homelab.
# No host-dependent values (no `config.sops`, no `config.home-manager`)
# `config` with other values from fleet should be OK though
{
  lib,
  privateConfig,
}: let
  hostType = lib.types.submoduleWith {
    modules = [./schema];
  };

  fleetModules = [
    {
      # schema
      options.homelab = lib.mkOption {
        type = lib.types.attrsOf hostType;
        default = {};
      };
    }
    # static values (fleet itself)
    (import ./homelab.nix {inherit privateConfig hostType;})
  ];
in {
  inherit hostType;
  fleet = (lib.evalModules {
    modules = fleetModules;
  }).config.homelab;

  hostModule = {
    options.homelab = lib.mkOption {
      type = hostType;
      default = {};
    };
  };
}
