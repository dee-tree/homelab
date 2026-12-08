{
  fleet,
  nixpkgs,
  lib,
  flake-utils,
  ...
}:
flake-utils.lib.eachDefaultSystem (
  system: let
    pkgs = nixpkgs.legacyPackages.${system};

    utilFiles = builtins.attrNames (
      lib.filterAttrs (_: type: type == "regular") (builtins.readDir ./lib)
    );

    utils = map (util: import ./lib/${util} { inherit fleet lib pkgs; }) utilFiles;
  in {
    # Exposed as public non-standardized API for flake
    homelab = (builtins.listToAttrs (
      map (util: {
        "${util}" = import ./lib/util { inherit lib pkgs; };
      }) utilFiles
    ));

    # Exposed as flake dev-shell
    devShells.default = pkgs.mkShellNoCC {
      packages = with pkgs; [
        sops
        age
        jq
      ] ++ utils;
      shellHook = ''
        export SOPS_AGE_KEY_FILE="''${SOPS_AGE_KEY_FILE:-''${XDG_CONFIG_HOME:-$HOME/.config}/sops/age/keys.txt}"

        if [ ! -f "$SOPS_AGE_KEY_FILE" ]; then
            printf 'No age identity found at: %s\n' \
            "$SOPS_AGE_KEY_FILE"
            printf 'Create or restore your admin identity before decrypting secrets.\n'
        fi
      '';
    };

    # Exposed as flake-app
    apps = builtins.listToAttrs (map (util:
      lib.nameValuePair util.name {
        type = "app";
        program = lib.getExe util;
    }) (builtins.trace (toString utils) utils));
  }
)
