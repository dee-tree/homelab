{
  lib,
  private,
  hostnames,
}: let
  schema = [../modules/options];
  hostType = lib.types.submoduleWith {
    modules = schema;
    shorthandOnlyDefinesConfig = false;
  };

  dataModules = [
    {
      options.homelab = lib.mkOption {
        type = lib.types.attrsOf hostType;
        default = {};
      };
    }
    ./static
    {homelab = private;}
  ];

  fleetEval = lib.evalModules {
    modules = dataModules;
  };
in {
  fleet = fleetEval.config.homelab;
}
