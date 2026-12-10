{hostConfig, lib, ...}: let
  inherit (lib) mkOption types mkEnableOption;

  vlessClientOption = types.submodule {
    options = {
      id = mkOption {
        type = types.str;
        description = "vless client id";
      };

      sid = mkOption {
        type = types.str;
        description = "vless client short id";
      };

      username = mkOption {
        type = types.str;
        description = "vless client name / email";
      };
    };
  };
in {
  options = {
    hostname = mkOption {
      type = types.str;
      description = "hostname where xray is hosted";
    };

    masking = {
      sni = mkOption {
        type = types.nullOr types.str;
        default = null;
        description = "Masking SNI domain";
      };
      service = mkOption {
        type = types.nullOr (types.enum (builtins.attrNames (hostConfig.services)));
        default = null;
        description = "local service which domain should be used for SNI masking";
      };
    };

    subscriptionSubPath = mkOption {
      type = types.str;
      default = "/"; # TODO: remove default
      description = "Path to subscriptions URL";
    };

    publicKey = mkOption {
      type = types.str;
      description = "Public key";
    };

    id = mkOption {
      type = types.nullOr types.str;
      default = null;
      description = "host uuid for hub authentication";
    };
    sid = mkOption {
      type = types.nullOr types.str;
      default = null;
      description = "host short id for hub authentication";
    };

    vlessClients = mkOption {
      type = types.listOf vlessClientOption;
      default = [];
      description = "xray vless client specification";
    };

    enableVlessInbound = mkEnableOption "Enable vless reality inbound";
  };
}
