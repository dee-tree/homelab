{config, cfg, scfg, lib, service, ...}: let
  inherit (lib) mkOption types;
  secretsSpec = import ./../../options/secrets-spec.nix { 
    inherit config lib service;
    inherit (scfg) runtimeUser;
  };
  home = config.users.users.${cfg.users.${scfg.runtimeUser}.name}.home;
in {
  port = mkOption {
    type = types.port;
    default = 3000;
    description = "Internal host http port for grafana";
  };

  stateDir = mkOption {
    type = types.path;
    default = "${home}/data/grafana/state";
    description = "Directory of persistent state data storage";
  };

  adminUsername = mkOption {
    type = types.str;
    description = "Admin username";
  };
  
  secrets = lib.mkOption {
    type = types.attrsOf secretsSpec;
    default = {
      admin_password = {
        mode = "0444"; # grafana container with different UID should be able to read it
      };
    };
  };

}
