{hostConfig, lib, ...}: let
  inherit (lib) mkOption types mkEnableOption;
in {
  options = {
    db = {
      image = mkOption {
        type = types.str;
      };
      label = mkOption {
        type = types.str;
      };

      dbName = mkOption {
        type = types.str;
      };
      dbUser = mkOption {
        type = types.str;
      };
    };
    redis = {
      image = mkOption {
        type = types.str;
      };
      label = mkOption {
        type = types.str;
      };
    };
    tika = {
      image = mkOption {
        type = types.str;
      };
      label = mkOption {
        type = types.str;
      };
    };
    gotenberg = {
      image = mkOption {
        type = types.str;
      };
      label = mkOption {
        type = types.str;
      };
    };

    ocrLanguages = mkOption {
      default = [ ];
      type = types.listOf types.str;
      description = "list of OCR languages for paperless";
    };
  };
}
