{
  lib,
  # service,
  # runtimeUser,
  ...
}: let
  inherit (lib) mkOption mkEnableOption types;
in
  types.submodule ({name, ...}: let
    # id = "${service}/${name}";
    fileModeType = types.strMatching "[0-7]{3,4}";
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
      };
      placeholder = mkOption {
        type = types.str;
        # readOnly = true;
      };
      description = mkOption {
        type = types.str;
        default = "Secret definition";
      };
    };
  })
