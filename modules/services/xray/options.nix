{
  config,
  scfg,
  lib,
  service,
  ...
}: let
  inherit (lib) mkOption types mkEnableOption;
  secretsSpec = import ./../../options/secrets-spec.nix {
    inherit config lib service;
    inherit (scfg) runtimeUser;
  };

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
  hostname = mkOption {
    type = types.str;
    description = "hostname where xray is hosted";
  };

  maskingSni = mkOption {
    type = types.str;
    description = "Masking SNI domain";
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

  vlessClients = mkOption {
    type = types.listOf vlessClientOption;
    default = [];
    description = "xray vless client specification";
  };

  enableVlessInbound = mkEnableOption "Enable vless reality inbound";

  secrets = lib.mkOption {
    type = types.attrsOf secretsSpec;
    default = {
      vless_private_key = {
        key = "vless/private_key";
      };
    };
  };
}
