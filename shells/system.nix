# system-manager module
{fleet, lib, pkgs, ...}: let
  utilFiles = builtins.attrNames (
    lib.filterAttrs (_: type: type == "regular") (builtins.readDir ./lib)
  );

  utils = map (util: import ./lib/${util} { inherit fleet lib pkgs; }) utilFiles;
in {
  # Exposed as system-level package to the host
  config.environment.systemPackages = utils;
}
