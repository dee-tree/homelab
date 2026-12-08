{name}: {...}: let
  mkPodmanService = import ../../../lib/mk-podman-service.nix;

  home = {
    config,
    hostConfig,
    derived,
    fleet,
    lib,
    ...
  }: let
    scfg = hostConfig.services.xray;
    xrayConfig = import ./config/config.nix {
      inherit lib fleet derived;
      cfg = hostConfig;
      privateKey = scfg.secrets.vless_private_key.placeholder;
    };
  in {
    sops.templates."xray-config.json" = lib.mkIf scfg.enable {
      mode = "0400";
      content = builtins.toJSON xrayConfig;
    };
    systemd.user.tmpfiles.rules = [
      "d /var/log/xray 0770 - - - -"
    ];
  };

  service = mkPodmanService {
    inherit name;
    containers = import ./stack.nix;
    homeExtra = home;
  };
in {
  imports = [service];
}
