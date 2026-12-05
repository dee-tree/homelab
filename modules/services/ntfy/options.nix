{
  config,
  cfg,
  scfg,
  lib,
  secretsSpec,
  ...
}: let
  inherit (lib) mkOption types;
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
      alertmanager_token = {
        mode = "0444"; # make able to read within alertmanager container (with another uid)
      };
      flamingo_hash = {};
    };
  };
}
