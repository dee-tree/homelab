{
  lib,
  pkgs,
  ...
}: let
  doas = import ./doas.nix {inherit pkgs;};
  initIdentity = import ./sops-init-identity.nix {inherit pkgs;};
  identities = {
    root = {
      user = "root";
      keyFile = "/var/lib/sops/key.txt";
    };
    monitoring = {
      user = "monitoring";
      keyFile = "/var/lib/monitoring/.config/sops/age/keys.txt";
    };
    backup = {
      user = "homelab-backup";
      keyFile = "/var/lib/homelab-backup/.config/sops/age/keys.txt";
    };
    worker = {
      user = "worker";
      keyFile = "/var/lib/worker/.config/sops/age/keys.txt";
    };
  };

  # TODO: update runAs with:
  # target=${lib.escapeShellArg id.user}
  # me=$(id -un)

  # if [ "$me" = "$target" ]; then
  #   ${lib.getExe initIdentity} ${lib.escapeShellArg id.keyFile}
  # elif [ "$(id -u)" -eq 0 ]; then
  #   runuser -u "$target" -- ${lib.getExe initIdentity} ${lib.escapeShellArg id.keyFile}
  # else
  #   echo "run as root or as $target (current: $me)" >&2
  #   exit 1
  # fi
  #
  runAs = id: ''
    if [ "$(id -un)" = ${lib.escapeShellArg id.user} ]; then
      ${lib.getExe initIdentity} ${lib.escapeShellArg id.keyFile}
    else
      doas ${id.user} ${lib.getExe initIdentity} ${lib.escapeShellArg id.keyFile}
    fi
  '';

  initHostIdentities = pkgs.writeShellApplication {
    name = "sops-init-host";
    runtimeInputs = [doas initIdentity];
    text = lib.concatStringsSep "\n" (lib.mapAttrsToList (name: id: ''
        printf '\n== %s ==\n' ${lib.escapeShellArg name}
        ${runAs id}
      '')
      identities);
  };
in initHostIdentities
