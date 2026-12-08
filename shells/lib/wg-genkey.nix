{pkgs,...}: let
in
  pkgs.writeShellApplication {
    name = "wg-genkey";
    runtimeInputs = [pkgs.wireguard-tools];
    text = ''
      wg genkey | sh -c 'k=$(cat); echo "private: $k"; echo "public:  $(printf %s "$k" | wg pubkey)"'
    '';
  }
