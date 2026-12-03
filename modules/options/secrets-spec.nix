{
  config,
  lib,
  service,
  runtimeUser,
  ...
}: let
  inherit (lib) mkOption mkEnableOption types;
in
  types.submodule ({name, ...}: let
    cfg = config.homelab;
    id = "${service}/${name}";
    fileModeType = types.strMatching "[0-7]{3,4}";
    user = cfg.users.${cfg.services.${service}.runtimeUser}.name;
  in {
    options = {
      key = lib.mkOption {
        type = types.str;
        default = name;
      };
      mode = lib.mkOption {
        type = fileModeType;
        default = "0400";
      };
      path = mkOption {
        type = types.path;
        default =
          if runtimeUser == "root"
          then config.sops.secrets.${id}.path
          else config.home-manager.users.${user}.sops.secrets.${id}.path;
      };
      placeholder = mkOption {
        type = types.str;
        readOnly = true;
        default =
          if runtimeUser == "root"
          then config.sops.placeholder.${id}
          else config.home-manager.users.${user}.sops.placeholder.${id};
      };
      description = mkOption {
        type = types.str;
        default = "Secret definition";
      };
    };
  })
