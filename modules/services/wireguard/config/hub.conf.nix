{ cfg, scfg, lib, ... }:
let
sub = lib.last (lib.splitString "/" cfg.mesh.subnet);

internalIp = cfg.mesh.hosts.${cfg.hostname}.internalIp;
in

''
[Interface]
Address    = ${internalIp}/${sub}
ListenPort = 51820            # firewall: NOT open publicly, only reached via Xray on loopback
PrivateKey = EOd51Bz4BD6nmFkJuFWWf4Kq1ukagi9y+C7xQlsxt2o= # TODO: do not use it. Only show for example
MTU        = 1280

# deeberry
[Peer]
PublicKey  = NDsqH6MBiuWYuJ5zXu3PwABoMHUiJSoDP7HVogDnuEc=
AllowedIPs = 10.100.1.1/${sub}

# [Peer]  # exit1: reachable directly, both are public nodes
# PublicKey  = <exit1 pub>
# AllowedIPs = 10.100.0.2/32
# Endpoint   = exit1.example.net:51820
# PersistentKeepalive = 25

# [Peer]  # phone-style client with a real WG key (optional)
# PublicKey  = <client pub>
# AllowedIPs = 10.100.0.101/32
''
