{hostConfig, lib, ...}: let
  inherit (lib) mkOption types mkEnableOption;
in {
  options = {
    searxng = {
      image = mkOption {
        type = types.str;
      };
      label = mkOption {
        type = types.str;
      };
    };
    meili = {
      image = mkOption {
        type = types.str;
      };
      label = mkOption {
        type = types.str;
      };
    };
    mongo = {
      image = mkOption {
        type = types.str;
      };
      label = mkOption {
        type = types.str;
      };
    };
  };
}
