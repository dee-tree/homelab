{
  config,
  lib,
  ...
}: let
  inherit (lib) mkOption types mkEnableOption;
in {
  options = {
    # `disableWithReason` serves as hardening for important things with reasonable cost.
    disableWithReason = mkOption {
      type = types.nullOr types.str;
      default = null;
      description = "Reason why restic should be disabled on this node";
    };
  };
}
