{ name }:
{ pkgs, ... }:
let
mkPodmanService = import ../../../lib/mk-podman-service.nix;

home = {
  hostConfig,
  lib,
  pkgs,
  ...
}: let
  scfg = hostConfig.services.crowdsec;
  crowdsecConfig = pkgs.writeText "config.yaml" (import ./config/config.yaml.nix {inherit hostConfig scfg lib;});
in {
  # config.yaml.local has precedence over config.yaml:
  # https://docs.crowdsec.net/docs/configuration/crowdsec_configuration/#overriding-values
  home.activation.crowdsec-config = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    install -D -m 0644 ${crowdsecConfig} "/var/lib/crowdsec/config/config.yaml.local"
  '';
};

service = mkPodmanService {
  inherit name;
  homeExtra = home;
  system = import ./firewall-bouncer.nix;
  containers = import ./stack.nix;
};
in
{
  imports = [ service ];
}
