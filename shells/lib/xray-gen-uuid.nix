  {pkgs,...}: let
  in
    pkgs.writeShellApplication {
      name = "xray-gen-uuid";
      runtimeInputs = [pkgs.xray pkgs.openssl];
      text = ''
        uuid=$(xray uuid)
        sid=$(openssl rand -hex 8)
        printf "uuid: %s\n" "$uuid"
        printf "sid:  %s\n" "$sid"
      '';
    }
