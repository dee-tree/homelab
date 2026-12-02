# system-manager module
{pkgs, ...}: let
  do-as = import ./lib/do-as.nix {inherit pkgs;};
in {
  # Exposed as system-level package to the host
  config.environment.systemPackages = [
    do-as
  ];
}
