{config, scfg, lib, service, ...}: let
  inherit (lib) mkOption types mkEnableOption;
  secretsSpec = import ./../../options/secrets-spec.nix { 
    inherit config lib service;
    inherit (scfg) runtimeUser;
  };
in {
  secrets = lib.mkOption {
    type = types.attrsOf secretsSpec;
    default = {
      private_key = {};
    };
  };
}
