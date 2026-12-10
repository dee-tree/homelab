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
    AllowedIPs = ${mcfg.internalIp}/32 # only the address itself
    # PersistentKeepalive = 25
  '';

  peerHosts = lib.filterAttrs (hostname: _: hostname != cfg.hostname) cfg.mesh.hosts;
  peers = lib.mapAttrsToList mkPeer peerHosts;
  wgrule = "-p udp --dport 51820 -m comment --comment wireguard -j ACCEPT";
in ''
  # hub ${cfg.hostname}
  [Interface]
  Address    = ${internalIp}/${sub}
  ListenPort = 51820            # firewall: NOT open publicly, only reached via xray on loopback
  MTU        = 1280

  # Open wireguard port to public interface
  PostUp  = iptables -C INPUT ${wgrule} || iptables -I INPUT 1 ${wgrule}
  PostUp   = wg set %i private-key ${scfg.secrets.private_key.path} # load PrivateKey on PostUp; this allows to avoid storing it in nix store unencrypted
  PostUp   = iptables -I FORWARD 1 -i %i -o ${cfg.wan} -j ACCEPT
  PostUp   = iptables -I FORWARD 2 -i ${cfg.wan} -o %i -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
  # NATing ethernet access
  PostUp   = iptables -t nat -A POSTROUTING -s ${subnet} -o ${cfg.wan} -j MASQUERADE
  # access to node-exporter
  PostUp   = iptables -I INPUT 1 -i %i -s 10.100.0.0/16 -p tcp --dport 9100 -j ACCEPT
  # remove access to node-exporter
  PostDown = iptables -D INPUT -i %i -s 10.100.0.0/16 -p tcp --dport 9100 -j ACCEPT
  PostDown = iptables -D FORWARD -i %i -o ${cfg.wan} -j ACCEPT
  PostDown = iptables -D FORWARD -i ${cfg.wan} -o %i -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
  PostDown = iptables -t nat -D POSTROUTING -s ${subnet} -o ${cfg.wan} -j MASQUERADE
  PostDown = iptables -D INPUT ${wgrule} || true

  ${lib.concatStringsSep "\n\n" peers}
''
