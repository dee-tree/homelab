# Home tunnel


Test data:
EXAMPLE VALUES | DO NOT USE IN PROD:
EXAMPLE VALUES | DO NOT USE IN PROD:
EXAMPLE VALUES | DO NOT USE IN PROD:

❯ nix run nixpkgs#xray -- x25519
PrivateKey: UDUcm-wbzgwf7NFwmmJFS2MeRojCCBgLPU1LY3SCe2U
Password (PublicKey): zvu87n4MTblo7fgJMPvfFhRAbI67LFHWt9GarU0K_Uo
Hash32: d6t0joCDG4gLmsYTxPlFAZHHZB---gH9IJT6kz3f_iM
❯ nix run nixpkgs#xray -- uuid
917449a8-4332-4c99-9b2e-0b5c09e70c1e
❯ cat hub1.wg.key
EOd51Bz4BD6nmFkJuFWWf4Kq1ukagi9y+C7xQlsxt2o=
❯ nix shell nixpkgs#openssl -c openssl rand -hex 8
764cd4d3ba64acff



# user config:
```json
{
  "api": {
    "services": [
      "HandlerService",
      "LoggerService",
      "StatsService"
    ],
    "tag": "api"
  },
  "log": {
    "loglevel": "debug"
  },
  "inbounds": [
    {
      "tag": "wg-in",
      "listen": "0.0.0.0",
      "port": 51821,
      "protocol": "dokodemo-door",
      "settings": { "address": "127.0.0.1", "port": 51820, "network": "udp" }
    }
  ],
  "outbounds": [
    {
      "tag": "hub",
      "protocol": "vless",
      "settings": {
        "vnext": [{
          "address": "<nonono>",
          "port": 443,
          "users": [
            { "id": "<nonono>", "encryption": "none", "flow": "xtls-rprx-vision" }]
        }]
      },
      "streamSettings": {
        "network": "tcp",
        "security": "reality",
        "realitySettings": {
          "serverName": "<nonono>",
          "publicKey": "<nonono>",
          "shortId": "<nonono>",
          "fingerprint": "chrome"
        }
      }
    }
  ]
}
```


Spoke:
```conf
[Interface]
Address = 10.100.1.1/16
MTU = 1280
PrivateKey = YOKk0HILR9H2fhE5WSKMKhu1epjz4vMyC18BqAXuxWg= # TODO: only for educational purposes; do not use in production

[Peer]   # deelime (hub)
PublicKey = 19MZyeVm5Kvm1I2BZzxAlaIr9ly4YvlwgTXnV898iHg=
#AllowedIPs = 10.100.0.0/16
AllowedIPs = 0.0.0.0/0
Endpoint = 127.0.0.1:51821
PersistentKeepalive = 25
```
