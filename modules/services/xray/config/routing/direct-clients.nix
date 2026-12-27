{
  scfg,
  tags,
  lib,
  ...
}: let
  targetOf = client: let
    m = builtins.match "(.+)@(.+)" client.username;
  in if m == null then "direct" else "vless-${builtins.elemAt m 1}";

    byTarget = lib.groupBy targetOf scfg.vlessClients;
in {
  # enable = true;
  priority = 30;
  rules = lib.mapAttrsToList (
    tag: clients: {
      type = "field";
      user = map (client: client.username) clients;
      outboundTag = tags.outbound.${tag};
    }
  ) byTarget;
}
