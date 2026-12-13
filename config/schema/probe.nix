{lib}: let
  inherit (lib) mkOption types;
in
  types.submodule {
    options = {
      type = mkOption {
        type = types.enum ["http" "tcp" "tls" "dns" "icmp" "heartbeat" "systemd"];
        default = "http";
      };
      via = mkOption {
        type = types.enum ["overlay" "public"];
        default = "overlay";
      };
      expect = {
        status = mkOption {
          type = types.listOf types.str;
          default = ["2xx"];
        };
        # body = mkOption {
        #   type = types.nullOr types.str;
        #   default = null;
        # };
        # insecure = mkOption {
        #   type = types.bool;
        #   default = false;
        # }; # self-signed
      };
      interval = mkOption {
        type = types.str;
        default = "30s";
      };
      # severity = mkOption {
      #   type = types.enum ["info" "warning" "critical"];
      #   default = "warning";
      # };
      # from = mkOption {
      #   type = types.listOf types.str;
      #   default = [];
      # };
    };
  }
