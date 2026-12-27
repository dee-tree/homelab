{
  config,
  lib,
  ...
}: let
  inherit (lib) mkOption mkEnableOption types;
in {
  mesh.isHub = mkOption {
    type = types.bool;
    default = config.mesh.hub == config.hostname;
  };
  mesh.isExit = mkOption {
    type = types.bool;
    default = config.mesh.exit == config.hostname;
  };

  services.xray.maskingSni = mkOption {
    type = types.listOf types.str;
    default = let
      cfgSni = config.services.xray.masking.sni or null;
      cfgService = config.services.xray.masking.service or null;
    in
      assert cfgSni != null || cfgService != null || throw "Either `xray.masking.sni` or `xray.masking.service` should be set";
      assert cfgSni == null || cfgService == null || throw "Exactly one of `xray.masking.sni` and `xray.masking.service` should be set";
    if cfgSni != null then [ cfgSni ] else [ config.domain "www.${config.domain}" ];
  };
}
