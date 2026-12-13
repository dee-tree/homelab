{lib}: let
  inherit (lib) mkOption types;
in
  types.submodule {
    options = {
      protocol = mkOption {
        type = types.enum ["http" "https" "tcp" "udp"];
        default = "http";
      };
      hostPort = mkOption {
        type = types.nullOr types.port;
        default = null;
        description = "Port the service listens on at the host";
      };
      containerPort = mkOption {
        type = types.nullOr types.port;
        description = "Port the service listens on inside the container";
      };
      path = mkOption {
        type = types.str;
        default = "/";
      };
      subdomain = mkOption {
        type = types.nullOr types.str;
        default = null;
      };
      probes = mkOption {
        type = types.attrsOf (import ../probe.nix {inherit lib;} );
        default = {};
      };
    };
  }
