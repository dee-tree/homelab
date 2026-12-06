{
  config,
  lib,
  ...
}: let
  inherit (lib) mkOption mkEnableOption types;
in {
  mesh.isHub = lib.mkOption {
    type = lib.types.bool;
    default = config.mesh.hub == config.hostname;
  };
}
