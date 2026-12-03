{
  config,
  scfg,
  lib,
  service,
  ...
}: let
  inherit (lib) mkOption types mkEnableOption;
  secretsSpec = import ./../../options/secrets-spec.nix {
    inherit config lib service;
    inherit (scfg) runtimeUser;
  };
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
