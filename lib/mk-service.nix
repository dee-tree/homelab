{
  name, # service name
  home, # home-manager module
  system ? null, # system-manager module: { config, lib, scfg, user }: ...
  systemImports ? [],
}:

{ config, fleet, derived, lib, pkgs, ... }:

let
  cfg = config.homelab;
  scfg = cfg.services.${name};
  users = cfg.users;
  knownUsers = lib.concatStringsSep ", " (builtins.attrNames users);
  userOk = users ? ${scfg.runtimeUser}; # guard in case if attribute does not exist
  user = users.${scfg.runtimeUser};
in
{
  imports = systemImports;
  config = lib.mkIf scfg.enable (lib.mkMerge [
    {
      assertions = [
        {
          assertion = userOk || scfg.runtimeUser == "root";
          message =
            "homelab.services.${name}.runtimeUser = \"${scfg.runtimeUser}\" "
            + "is not in homelab.users (known: ${knownUsers}).";
        }
      ];
    }

    (lib.mkIf userOk {
      home-manager.users.${user.name}.imports = [ home ];
    })

    (if system != null then lib.mkIf (userOk || scfg.runtimeUser == "root") (system {
      inherit config cfg fleet derived lib scfg user pkgs;
    }) else {})
  ]);
}
