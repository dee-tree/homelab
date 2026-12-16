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
  mkPeer = hostname: mcfg:
  let optionalEverything = if hostname == cfg.mesh.exit then ", 0.0.0.0/0" else "";
  in ''
    # ${hostname}
    [Peer]
    PublicKey = ${mcfg.wgPubKey}
    AllowedIPs = ${mcfg.internalIp}/32${optionalEverything}
    # PersistentKeepalive = 25
  '';

  peerHosts = lib.filterAttrs (hostname: _: hostname != cfg.hostname) cfg.mesh.hosts;
  peers = lib.mapAttrsToList mkPeer peerHosts;
in ''
  # hub ${cfg.hostname}
  [Interface]
  Address    = ${internalIp}/${sub}
  ListenPort = 51820            # firewall: NOT open publicly, only reached via xray on loopback
  MTU        = 1280
  Table      = off

  ${lib.concatStringsSep "\n" wgQuickRules}

  ${lib.concatStringsSep "\n\n" peers}
''
