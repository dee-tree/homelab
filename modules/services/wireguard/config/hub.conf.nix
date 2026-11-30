{ cfg, scfg, lib, ... }:
let
sub = lib.last (lib.splitString "/" cfg.mesh.subnet);

internalIp = cfg.mesh.hosts.${cfg.hostname}.internalIp;
subnet = cfg.mesh.subnet;
in

''
[Interface]
Address    = ${internalIp}/${sub}
ListenPort = 51820            # firewall: NOT open publicly, only reached via Xray on loopback
PrivateKey = EOd51Bz4BD6nmFkJuFWWf4Kq1ukagi9y+C7xQlsxt2o= # TODO: do not use it. Only show for example
MTU        = 1280

PostUp   = iptables -I FORWARD 1 -i %i -o ${cfg.wan} -j ACCEPT
PostUp   = iptables -I FORWARD 2 -i ${cfg.wan} -o %i -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
# NATing ethernet access
PostUp   = iptables -t nat -A POSTROUTING -s ${subnet} -o ${cfg.wan} -j MASQUERADE
PostDown = iptables -D FORWARD -i %i -o ${cfg.wan} -j ACCEPT
PostDown = iptables -D FORWARD -i ${cfg.wan} -o %i -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
PostDown = iptables -t nat -D POSTROUTING -s ${subnet} -o ${cfg.wan} -j MASQUERADE

# deeberry
[Peer]
PublicKey  = NDsqH6MBiuWYuJ5zXu3PwABoMHUiJSoDP7HVogDnuEc=
AllowedIPs = 10.100.1.1/${sub}

# hawk
[Peer]
PublicKey  = oYcM8wjdsuVty8T/q7L04I7yWAovPJsLc6qLOziDOjs=
AllowedIPs = 10.100.1.2/${sub}

# [Peer]  # exit1: reachable directly, both are public nodes
# PublicKey  = <exit1 pub>
# AllowedIPs = 10.100.0.2/32
# Endpoint   = exit1.example.net:51820
# PersistentKeepalive = 25

# [Peer]  # phone-style client with a real WG key (optional)
# PublicKey  = <client pub>
# AllowedIPs = 10.100.0.101/32
''
