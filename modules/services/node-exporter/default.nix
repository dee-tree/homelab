{name}: {
  config,
  scfg,
  ...
}: let
  mkService = import ../../../lib/mk-service.nix;

  home = {
    hostConfig,
    lib,
    pkgs,
    ...
  }: {
  };

  service = mkService {
    inherit name home;
    systemImports = [ ./service.nix ];
  };
in {
  imports = [service];
}
