{
  cfg,
  scfg,
  sub,
  subnet,
  internalIp,
  wgQuickRules,
  lib,
  ...
}: let

  mkHub = hostname: mcfg: ''
    # hub ${hostname}
    [Peer]
    PublicKey = ${mcfg.wgPubKey}
    AllowedIPs = ${subnet}
    # AllowedIPs = 0.0.0.0/0 # To allow everything through the hub, add a route to hub IP through internet interface (not wg0) at the client.
    Endpoint = 127.0.0.1:51821 # to xray inbound
    PersistentKeepalive = 25
  '';

  hubHosts = lib.filterAttrs (hostname: _: hostname == cfg.mesh.hub) cfg.mesh.hosts;
  hubs = lib.mapAttrsToList mkHub hubHosts;
in
  assert cfg.services.xray.enable; # For mesh spoke peer, xray should be set on the host for transpor

    ''
      # spoke ${cfg.hostname}
      [Interface]
      Address = ${internalIp}/${sub} # IP in mesh
      MTU = 1280

      ${lib.concatStringsSep "\n" wgQuickRules}

      ${lib.concatStringsSep "\n\n" hubs}
    ''
