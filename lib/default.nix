{
  fleet,
  systemConfigs,
  lib,
  ...
}: let
  mkXrayRealityClientUri = import ./mk-xray-reality-client-uri.nix {
    inherit lib;
  };

  #
  # Public services that are exported in the flake
  #

  mkXrayClientUri = {
    cfg,
    host,
    clientName,
  }: let
    derived = fleet.${host}.derived;
    scfg = cfg.services.xray;
    client =
      lib.findFirst
      (client: (client.username or "") == clientName)
      (throw "Xray client ${clientName} not found")
      scfg.vlessClients;

    targetOf = client: let
      m = builtins.match "(.+)@(.+)" client.username;
    in if m == null then null else builtins.elemAt m 1;
    name = if (targetOf client) == null then host else "${host}->${targetOf client}";
  in
    mkXrayRealityClientUri {
      inherit client name;

      host = cfg.domain;
      publicKey = scfg.publicKey;

      serverName = builtins.head derived.services.xray.maskingSni;
    };
in {
  lib = {
    xrayClientUri =
      builtins.mapAttrs
      (host: system: let
        cfg = system.config.homelab;
        scfg = cfg.services.xray;
        clientNames = map (client: client.username) scfg.vlessClients;
      in
        builtins.listToAttrs (
          map (clientName: {
            name = clientName;
            value = mkXrayClientUri {
              inherit cfg host clientName;
            };
          })
          clientNames
        ))
      systemConfigs;
  };
}
