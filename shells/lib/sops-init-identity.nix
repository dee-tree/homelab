{pkgs,...}:
pkgs.writeShellApplication {
  name = "sops-init-identity";
  runtimeInputs = with pkgs; [
    age
    coreutils
  ];
  text = ''
    umask 077

    key_file="''${1:-''${SOPS_AGE_KEY_FILE:-''${XDG_CONFIG_HOME:-$HOME/.config}/sops/age/keys.txt}}"
    key_dir="$(dirname "$key_file")"

    mkdir -p "$key_dir"
    chmod 700 "$key_dir"

    if [ -e "$key_file" ] || [ -L "$key_file" ]; then
        printf 'Keeping existing identity: %s\n' "$key_file"
    else
        age-keygen -o "$key_file"
        printf 'Created identity: %s\n' "$key_file"
        printf 'Back up this private identity securely.\n'
    fi

    printf '\nPublic recipient:\n'
    age-keygen -y "$key_file"
  '';
}
