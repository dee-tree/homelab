{name}: {
  config,
  scfg,
  ...
}: let
  mkService = import ../../../lib/mk-service.nix;

  system = {...}: {
    imports = [./restore.nix];
  };

  home = {
    hostConfig,
    lib,
    pkgs,
    ...
  }: {
  };

  service = mkService {
    inherit name home system;
  };
in {
  imports = [service];
}
