{
  config,
  cfg,
  scfg,
  lib,
  service,
  ...
}: let
  inherit (lib) mkOption types;
  secretsSpec = import ./../../options/secrets-spec.nix { 
    inherit config lib service;
    inherit (scfg) runtimeUser;
  };
  home = config.users.users.${cfg.users.${scfg.runtimeUser}.name}.home;
in {
  stateDir = mkOption {
    type = types.path;
    default = "${home}/data/ntfy";
    description = "Path to persistent state data on the host";
  };

  secrets = lib.mkOption {
    type = types.attrsOf secretsSpec;
    default = {
      admin_hash = {};
      alertmanager_hash = {};
      alertmanager_token = {};
      flamingo_hash = {};
    };
  };
}
