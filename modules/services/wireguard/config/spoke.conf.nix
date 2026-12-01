{
  cfg,
  scfg,
  lib,
  ...
}: let
  sub = lib.last (lib.splitString "/" cfg.mesh.subnet);

  internalIp = cfg.mesh.hosts.${cfg.hostname}.internalIp;
  subnet = cfg.mesh.subnet;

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

  mkPeer = hostname: mcfg: ''
    # ${hostname}
    [Peer]
    PublicKey = ${mcfg.wgPubKey}
    AllowedIPs = ${mcfg.internalIp}/${sub}
    # PersistentKeepalive = 25
  '';

  peerHosts = lib.filterAttrs (hostname: _: hostname != cfg.mesh.hub && hostname != cfg.hostname) cfg.mesh.hosts;
  peers = lib.mapAttrsToList mkPeer peerHosts;
in
  assert cfg.services.xray.enable; # For mesh spoke peer, xray should be set on the host for transpor
  
    ''
      # spoke ${cfg.hostname}
      [Interface]
      Address = ${internalIp}/${sub} # IP in mesh
      MTU = 1280
      PrivateKey = YOKk0HILR9H2fhE5WSKMKhu1epjz4vMyC18BqAXuxWg= # TODO: only for educational purposes; do not use in production

      [Peer]   # deelime (hub)
      PublicKey = 19MZyeVm5Kvm1I2BZzxAlaIr9ly4YvlwgTXnV898iHg=
      AllowedIPs = 10.100.0.0/16
      # AllowedIPs = 0.0.0.0/0 # To allow everything through the hub, add a route to hub IP through internet interface (not wg0) at the client.
      Endpoint = 127.0.0.1:51821
      PersistentKeepalive = 25

      ${lib.concatStringsSep "\n\n" peers}
      
      ${lib.concatStringsSep "\n\n" hubs}

    ''
