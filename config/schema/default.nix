# Fleet schema for homelab config.
# No host-dependent values (no `config.sops`, no `config.home-manager`)
# `config` with other values from fleet should be OK though
{
  config,
  lib,
  ...
}: let
  inherit (lib) mkOption mkEnableOption types;

  # Restrict to characters that are safe inside nginx config and shell args.
  hostnameType = types.strMatching "[A-Za-z0-9]([A-Za-z0-9.-]*[A-Za-z0-9])?";

  mkServiceOpts = service: mkOption {
    default = {};
    type = lib.types.submoduleWith {
      modules = [
        ./services
        { _module.args.hostConfig = config; }
      ] ++ (lib.optional (builtins.pathExists ./services/${service}) ./services/${service});
    };
  };

  services = builtins.attrNames (
    lib.filterAttrs (_: type: type == "directory") (builtins.readDir ../services)
  );

  user = name: id: subUidShift: description: {
    ${name} = {
      name = mkOption {
        type = types.str;
        default = "${name}";
        description = description;
      };
      id = mkOption {
        type = types.int;
        default = id;
        description = "system '${name}' user uid";
      };
      subIdStart = mkOption {
        type = types.int;
        default = subUidShift * 100000 + 200000;
        description = "start of range mapping for the podman";
      };
    };
  };
in {
  options = {
    enable = mkEnableOption "Enable hosting on specified node";

    hostname = mkOption {
      type = hostnameType;
      default = "localhost";
      description = "Public hostname";
    };

    system = mkOption {
      type = types.str;
      default = "x86_64-linux";
      description = "Host system";
    };

    timezone = mkOption {
      type = types.str;
      default = "Europe/London";
      description = "Host timezone";
    };

    users = lib.mergeAttrsList [
      (user "worker"     800 0 "System user capable running services")
      (user "backup"     891 1 "System user capable backing services persistend data up")
      (user "monitoring" 810 2 "System user responsible for host monitoring organization")
    ];

    domain = mkOption {
      type = types.str;
      description = "Domain name backed the server";
    };

    wan = mkOption {
      type = types.str;
      description = "Phisical interface name on the node";
      example = "eth0";
    };

    publicIp4 = mkOption {
      type = types.str;
      description = "Public IPv4 address of the node";
    };

    verbose = mkEnableOption "Should verbose logging be enabled for the whole host";

    services = lib.genAttrs services mkServiceOpts;

    monitoring = import ./monitoring.nix {
      inherit lib;
    };

    mesh = import ./mesh.nix {
      inherit lib;
    };

    secrets = import ./secrets.nix {
      inherit lib;
    };

    derived = import ./derived.nix {
      inherit config lib;
    };
  };
}
