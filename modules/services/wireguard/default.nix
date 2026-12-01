{name}: {config, ...}: let
  mkService = import ../../../lib/mk-service.nix;
  # cfg = config.homelab;
  # scfg = cfg.services.wireguard;
  # isHub = cfg.mesh.hub == cfg.hostname;

  home = {...}: {
  };
  system = import ./service.nix;

  service = mkService {
    inherit name system home;
  };
in {
  imports = [service];
}
