{pkgs}:
pkgs.writeShellApplication rec {
  name = "do-as";
  runtimeInputs = [pkgs.systemd];
  text = ''
      # TODO: FIX SCRIPT
    if [ "$#" -lt 2 ]; then echo "usage: ${name} <user> <cmd...>" >&2; exit 2; fi
    u="$1"; shift
    case "$u" in monitoring|worker|homelab-backup) ;; *) echo "unknown user: $u" >&2; exit 2 ;; esac
    uid="$(id -u "$u")"
    rt="/run/user/$uid"
    if [ ! -S "$rt/bus" ]; then
        echo "no user manager for $u (is lingering enabled?)" >&2; exit 1
    fi
    cd /
    exec sudo -u "$u" env \
        HOME="$(getent passwd "$u" | cut -d: -f6)" \
        XDG_RUNTIME_DIR="$rt" \
        DBUS_SESSION_BUS_ADDRESS="unix:path=$rt/bus" \
        "$@"
  '';
}
