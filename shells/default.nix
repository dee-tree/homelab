{
  nixpkgs,
  lib,
  flake-utils,
}:
flake-utils.lib.eachDefaultSystem (
  system: let
    pkgs = nixpkgs.legacyPackages.${system};
    doas = import ./lib/doas.nix { inherit pkgs; };
    testNtfyLocal = import ./lib/test-ntfy-local.nix { inherit pkgs; };
    wg-genkey = import ./lib/wg-genkey.nix { inherit pkgs; };
    sops-init-identity = import ./lib/sops-init-identity.nix { inherit pkgs; };
    sops-init-host = import ./lib/sops-init-host.nix { inherit lib pkgs; };

  in {
    # Exposed as public non-standardized API for flake
    homelab = {
      inherit doas testNtfyLocal sops-init-identity wg-genkey;
    };

    # Exposed as flake dev-shell
    devShells.default = pkgs.mkShellNoCC {
      packages = with pkgs; [
        sops
        age
        jq
        doas
        testNtfyLocal
        sops-init-identity
        sops-init-host
        wg-genkey
      ];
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
    apps = {
      sops-init-identity = {
        type = "app";
        program = "${sops-init-identity}/bin/sops-init-identity";
      };
      sops-init-host = {
        type = "app";
        program = "${sops-init-identity}/bin/sops-init-host";
      };
      doas = {
        type = "app";
        program = "${doas}/bin/doas";
      };
      test-ntfy-local = {
        type = "app";
        program = "${testNtfyLocal}/bin/test-ntfy-local";
      };
      wg-genkey = {
        type = "app";
        program = "${wg-genkey}/bin/wg-genkey";
      };
    };
  }
)
