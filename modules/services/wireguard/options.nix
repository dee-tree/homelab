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
      private_key = {};
    };
  };
}
