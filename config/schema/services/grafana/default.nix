{lib, ...}: let
  inherit (lib) mkOption types;
in {
  options = {
    port = mkOption {
      type = types.port;
      default = 3000;
      description = "Internal host http port for grafana";
    };

    adminUsername = mkOption {
      type = types.str;
      description = "Admin username";
    };
  };
}
