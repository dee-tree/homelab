{
  cfg,
  derived,
  privateKey,
  scfg,
  tags,
  ...
}: let
  verbose = cfg.verbose || scfg.verbose;
  
  mkClient = client: {
    email = client.username;
    flow = "xtls-rprx-vision";
    id = client.id;
  };
  
  realityInbound = {
    tag = tags.inbound.vless;
    # listen = "0.0.0.0";
    port = "443";
    protocol = "vless";
    settings = {
      clients = map mkClient scfg.vlessClients;
      decryption = "none";
    };
    sniffing = {
      enabled = true;
      destOverride = [
        "http"
        "tls"
        "quic"
      ];
    };
    streamSettings = {
      network = "raw";
      security = "reality";
      realitySettings = {
        target = "traefik:443"; # <- host as redirection target when connection is not reality
        privateKey = privateKey; # ${scfg.publicKey}
        maxTimeDiff = 86400000; # accept only connections with client time in range of 1 day precision (to avoid time difference attack)
        serverNames = [
          # TLS Certificate SAN names
          derived.services.xray.maskingSni
        ];
        shortIds =
          map (client: client.sid) scfg.vlessClients;
        show = verbose; # verbose reality logging
        xver = 1;
      };
      sockopt = {
        acceptProxyProtocol = true;
      };
    };
  };
in {
  enable = scfg.enableVlessInbound;
  inbounds = [realityInbound];
}
