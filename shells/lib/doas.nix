{pkgs,...}:
pkgs.writeShellApplication rec {
  name = "doas"; # "Do as"
  runtimeInputs = [pkgs.systemd];
  text = ''
    if [ "$#" -lt 2 ]; then echo "usage: ${name} <user> <cmd...>" >&2; exit 2; fi
    u="$1"; shift
    case "$u" in monitoring|worker|homelab-backup) ;; *) echo "unknown user: $u" >&2; exit 2 ;; esac
    uid="$(id -u "$u")"
    rt="/run/user/$uid"
    user_path="/etc/profiles/per-user/$u/bin:/usr/local/bin:/usr/bin:/bin"

    cd /
    sudo -H -u "$u" \
    env \
    -u DBUS_SESSION_BUS_ADDRESS \
    XDG_RUNTIME_DIR="$rt" \
    PATH="$user_path" \
    /usr/bin/systemd-run --user --quiet --collect --wait --pipe --working-directory=/ --setenv=PATH="$user_path" \
    -- "$@"
  '';
}
