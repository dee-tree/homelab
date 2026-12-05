{
  lib,
  secretsSpec,
  ...
}: let
  inherit (lib) mkOption types mkEnableOption;
in {
  secrets = lib.mkOption {
    type = types.attrsOf secretsSpec;
    default = {
      vless_private_key = {
        key = "vless/private_key";
      };
    };
  };
}
