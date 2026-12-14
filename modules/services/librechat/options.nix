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
  dataDir = mkOption {
    type = types.path;
    default = "${home}/data/librechat";
    description = "Path to persistent data on the host";
  };


  secrets = lib.mkOption {
    type = types.attrsOf secretsSpec;
    default = {
      creds_key = {};
      creds_iv = {};
      jwt_secret = {};
      jwt_refresh_secret = {};
      meili_master_key = {};
      openrouter_api_key = {};
      postgres_password = {}; # Unused, reserved for RAG?
      keenable_api_key = {};
      searxng_secret = {};
    };
  };
}
