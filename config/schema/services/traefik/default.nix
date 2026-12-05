{lib, ...}: let
  inherit (lib) mkOption types mkEnableOption;
in {
  options = {
    acme.email = mkOption {
      type = types.str;
      description = "email for acme";
    };

    firewallBouncerVersion = mkOption {
      type = types.str;
      description = "version of crowdsec firewall bouncer plugin";
    };

    enableDashboard = mkEnableOption "enable traefik dashboard";
    enablePrometheusMetrics = mkEnableOption "enable traefik prometheus metrics export";
  };
}
