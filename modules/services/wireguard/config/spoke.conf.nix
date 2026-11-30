{}:
''
[Interface]
Address = 10.100.1.1/16 # IP in mesh
MTU = 1280
PrivateKey = YOKk0HILR9H2fhE5WSKMKhu1epjz4vMyC18BqAXuxWg= # TODO: only for educational purposes; do not use in production

[Peer]   # deelime (hub)
PublicKey = 19MZyeVm5Kvm1I2BZzxAlaIr9ly4YvlwgTXnV898iHg=
AllowedIPs = 10.100.0.0/16
# AllowedIPs = 0.0.0.0/0 # To allow everything through the hub, add a route to hub IP through internet interface (not wg0) at the client.
Endpoint = 127.0.0.1:51821
PersistentKeepalive = 25

''
