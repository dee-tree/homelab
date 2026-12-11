{ config, lib, ... }:
let
  ucfg = config.homelab.users.backup;
in
{
  imports = [ ./backup-reader-group.nix ];
  users.users.${ucfg.name}.extraGroups = [ "adm" ]; # for syslogs access
}
