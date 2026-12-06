{name}: {config, ...}: let
  mkService = import ../../../lib/mk-service.nix;
  home = {...}: {
  };
  system = import ./service.nix;

  service = mkService {
    inherit name system home;
  };
in {
  imports = [service];
}
