{pkgs,...}:
pkgs.writeShellApplication {
  name = "sops-gen";
  runtimeInputs = with pkgs; [
    sops
    coreutils
  ];
  text = ''
    # usage: sops-gen <file> <sops-path> [--force] [--] <command...>

    die() { echo "sops-gen: $*" >&2; exit 1; }

    usage() {
    cat <<'EOF'
    usage: sops-gen <file> <path> [--force] [--create] [--] <command...>

    Generate a value by running <command> and store its stdout in the encrypted
    field at <path> of <file>.

    <path> uses sops' own syntax, e.g. '["inbounds"][0]["settings"]["clients"][0]["id"]'
    --create  create the file (encrypted skeleton) if it does not exist
    --force   overwrite an already-set field

    examples:
    sops-gen hosts/deecherry/secrets/xray.yaml '["uuid"]' -- xray uuid
    sops-gen hosts/deecherry/secrets/xray.yaml '["vless"]["private_key"]' -- \
        sh -c 'xray x25519 | awk -F": " "/^Private/ {print \$2}"'
    sops-gen hosts/deecherry/secrets/xray.yaml '["grafana"]["admin_password"]' -- sh -c 'openssl rand -hex 8'
    EOF
    }

    [[ $# -ge 3 ]] || { usage >&2; exit 2; }
    file=$1; path=$2; shift 2
    create=0
    force=0

    while [[ ''${1:-} == -* ]]; do
    case $1 in
        --force|-f) force=1 ;;
        --create|-c) create=1 ;;
        --) shift; break ;;
        *) die "unknown option: $1" ;;
    esac
    shift
    done

    # ---------------------------------------------------------------------------
    # 1. bootstrap — an empty mapping is the smallest document sops accepts
    # ---------------------------------------------------------------------------
    if [[ ! -f $file ]]; then
      [[ $create == 1 ]] || die "no such file: $file (pass --create to bootstrap it)"
      mkdir -p "$(dirname -- "$file")"
      printf '{}\n' > "$file"
      sops --encrypt --in-place "$file" \
        || die "could not encrypt new file $file (check .sops.yaml creation rules)"
    fi

    sops filestatus "$file" >/dev/null 2>&1 || die "$file is not a sops-encrypted file"

    if [[ $force != 1 ]]; then
    current=$(sops decrypt --extract "$path" "$file" 2>/dev/null || true)
    [[ -n $current && $current != null ]] && die "field $path already set (use --force)"
    fi

    value=$("$@") || die "generator failed"
    [[ -n $value ]] || die "generator produced no output"
    value=''${value%$'\n'}

    # JSON-encode (handles quotes/newlines) and hand over on stdin: not in argv
    printf '%s' "$value" | jq -Rs . | sops set --value-stdin "$file" "$path"
  '';
}
