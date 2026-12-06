{
  lib,
  pkgs,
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

  runAs = id: ''
    if [ "$(id -un)" = ${lib.escapeShellArg id.user} ]; then
      ${lib.getExe initIdentity} ${lib.escapeShellArg id.keyFile}
    else
      doas -u ${id.user} ${lib.getExe initIdentity} ${lib.escapeShellArg id.keyFile}
    fi
  '';

  mkInitApp = name: id:
    pkgs.writeShellApplication {
      name = "init-secret-identity-${name}";
      runtimeInputs = [doas];
      text = ''
        ${runAs id}
      '';
    };
  initHostIdentities = pkgs.writeShellApplication {
    name = "init-secret-host-identities";
    runtimeInputs = [pkgs.doas];
    text = lib.concatStringsSep "\n" (lib.mapAttrsToList (name: id: ''
        printf '\n== %s ==\n' ${lib.escapeShellArg name}
        ${runAs id}
      '')
      identities);
  };
in initHostIdentities
