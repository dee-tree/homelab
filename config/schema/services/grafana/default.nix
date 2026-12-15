{lib, ...}: let
  inherit (lib) mkOption types;
in {
  options = {
    port = mkOption {
      type = types.port;
      default = 3000;
      description = "Internal host http port for grafana";
    };

    postgres = {
      image = mkOption {
        type = types.str;
      };
      label = mkOption {
        type = types.str;
      };
    };

    adminUsername = mkOption {
      type = types.str;
      description = "Admin username";
    };
  };
}
