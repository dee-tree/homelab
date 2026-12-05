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
      traefik_bouncer_api_key = {
        description = ''
          Host-side runtime file containing the Traefik bouncer's
          CrowdSec LAPI key. The file is mounted read-only into Traefik.
        '';
      };
      firewall_bouncer_api_key = {
        description = ''
          Host-side runtime file containing the firewall bouncer's
          CrowdSec LAPI key. The file is mounted read-only into Traefik.
        '';
      };
    };
  };
}
