{lib, ...}: let
inherit (lib) mkOption mkEnableOption types;

in {
  directory = lib.mkOption {
    type = lib.types.path;
    description = "Directory containing encrypted host secrets.";
  };
}
