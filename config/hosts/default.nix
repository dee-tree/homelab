{lib, ...}: let
  hostnames = builtins.attrNames (
    lib.filterAttrs (_: type: type == "directory") (builtins.readDir ./.)
  );

  mkhost = host: {
    imports = lib.optional (builtins.pathExists ./${host}) ./${host};
  };
in {
  homelab = lib.genAttrs hostnames mkhost;
}
