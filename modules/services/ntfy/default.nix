{name}: {...}: let
  mkPodmanService = import ../../../lib/mk-podman-service.nix;

  home = {
    config,
    hostConfig,
    lib,
    ...
  }: let
    scfg = hostConfig.services.ntfy;
    adminHash = config.sops.placeholder."ntfy/admin_hash";
    alertManagerHash = config.sops.placeholder."ntfy/alertmanager_hash";
    alertManagerToken = config.sops.placeholder."ntfy/alertmanager_token";
    flamingoHash = config.sops.placeholder."ntfy/flamingo_hash";
  in {
    sops.templates."ntfy.env" = lib.mkIf scfg.enable {
      mode = "0400";
      content = ''
        NTFY_AUTH_USERS=admin:${adminHash}:admin,alertmanager:${alertManagerHash}:user,flamingo:${flamingoHash}:user
        NTFY_AUTH_TOKENS=alertmanager:${alertManagerToken}:Alertmanager
      '';
    };
  };

  service = mkPodmanService {
    inherit name;
    containers = import ./stack.nix;
    homeExtra = home;
    systemImports = [ ./firewall.nix ];
  };
in {
  imports = [service];
}
