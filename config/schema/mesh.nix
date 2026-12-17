{lib, ...}: let
  inherit (lib) mkOption mkEnableOption types;

  hostType = {hostname, ...}: {
    options = {
      internalIp = mkOption {
        type = types.str;
        description = "Internal mesh IP of the node";
      };
      wgPubKey = mkOption {
        type = types.str;
        description = "Wireguard public key of the node";
      };
      vlessPubKey = mkOption {
        type = types.str;
        description = "Xray public key of the node inbound";
      };
      vlessSniName = mkOption {
        type = types.str;
        description = "Xray SNI name of the node inbound";
      };
    };
  };
in {
  enable = mkEnableOption "Should mesh network be enabled on this host";
  hub = mkOption {
    type = types.str;
    description = "Hub node hostname for mesh network";
  };
  exit = mkOption {
    type = types.str;
    description = "Exit node hostname for mesh network";
  };
  subnet = mkOption {
    type = types.str;
    description = "Mesh network subnet";
  };

  dns = {
    internalIp = mkOption {
      type = types.str;
      description = "Internal mesh IP of the DNS server";
    };
  };

  hosts = mkOption {
    type = types.attrsOf (types.submodule hostType);
    default = {};
  };
}
