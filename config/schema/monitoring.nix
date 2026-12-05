{lib, ...}: let
inherit (lib) mkOption mkEnableOption types;
in {
  enable = mkEnableOption "Should montioring be enabled in this host";
}
