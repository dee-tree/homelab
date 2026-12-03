{
  cfg,
  scfg,
  lib,
  ...
}: let
  sub = lib.last (lib.splitString "/" cfg.mesh.subnet);

  internalIp = cfg.mesh.hosts.${cfg.hostname}.internalIp;
  subnet = cfg.mesh.subnet;

  mkPeer = hostname: mcfg: ''
    # ${hostname}
    [Peer]
    PublicKey = ${mcfg.wgPubKey}
    AllowedIPs = ${mcfg.internalIp}/${sub}
    # PersistentKeepalive = 25
  '';

  peerHosts = lib.filterAttrs (hostname: _: hostname != cfg.mesh.hub) cfg.mesh.hosts;
  peers = lib.mapAttrsToList mkPeer peerHosts;
in ''
  # hub ${cfg.hostname}
  [Interface]
  Address    = ${internalIp}/${sub}
  ListenPort = 51820            # firewall: NOT open publicly, only reached via xray on loopback
  MTU        = 1280

  PostUp   = wg set %i private-key ${scfg.secrets.privateKey.path} # load PrivateKey on PostUp; this allows to avoid storing it in nix store unencrypted
  PostUp   = iptables -I FORWARD 1 -i %i -o ${cfg.wan} -j ACCEPT
  PostUp   = iptables -I FORWARD 2 -i ${cfg.wan} -o %i -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
  # NATing ethernet access
  PostUp   = iptables -t nat -A POSTROUTING -s ${subnet} -o ${cfg.wan} -j MASQUERADE
  PostDown = iptables -D FORWARD -i %i -o ${cfg.wan} -j ACCEPT
  PostDown = iptables -D FORWARD -i ${cfg.wan} -o %i -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
  PostDown = iptables -t nat -D POSTROUTING -s ${subnet} -o ${cfg.wan} -j MASQUERADE

  ${lib.concatStringsSep "\n\n" peers}
''
