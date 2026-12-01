{lib, ...}: let
  inherit (lib) mkOption types mkEnableOption;
in {

  privateKeyFile = mkOption {
    type = types.path;
    description = "Path to file with wireguard private key for the host";
  };
}
