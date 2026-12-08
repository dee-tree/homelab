{
  lib,
  cfg,
  fleet,
  derived,
  privateKey
}: let
  scfg = cfg.services.xray;
  verbose = cfg.verbose || scfg.verbose || true;
  isHub = derived.mesh.isHub;
  hubSni = fleet.${cfg.mesh.hub}.derived.services.xray.maskingSni;
  hubPubKey = fleet.${cfg.mesh.hub}.services.xray.publicKey;
  hubAddress = fleet.${cfg.mesh.hub}.domain;

  wgClients = lib.attrNames (lib.filterAttrs (hostname: _: builtins.hasAttr hostname fleet && hostname != cfg.hostname) cfg.mesh.hosts);
  mkClient = client: {
    email = client.username;
    flow = "xtls-rprx-vision";
    id = client.id;
  };

  # Route wg mesh clients to local wireguard destination
  mkWgRouting = clients: {
    user = clients;
    network = "udp";
    outboundTag = wgLocalOutbound.tag;
  };

  realityInbound = {
    tag = "reality-in";
    # listen = "0.0.0.0";
    port = "443";
    protocol = "vless";
    settings = {
      clients =
        map
        mkClient
        scfg.vlessClients;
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
          map
          (client: client.sid)
          scfg.vlessClients;
        show = verbose; # verbose reality logging
        xver = 1;
      };
      sockopt = {
        acceptProxyProtocol = true;
      };
    };
  };

  wgLocalInbound = {
    tag = "wg-in";
    listen = "0.0.0.0";
    port = 51821;
    protocol = "tunnel";
    settings = {
      rewriteAddress = "host.containers.internal";
      rewritePort = 51820;
      allowedNetwork = "udp";
    };
  };

  hubOutbound = {
    tag = "to-hub";
    protocol = "vless";
    settings = {
      vnext = [{
        address = hubAddress;
        port = 443;
        users = [{
          id = "TODO: template";
          encryption = "none";
          flow = "xtls-rprx-vision";
        }];
      }];
    };
    streamSettings = {
      network = "tcp";
      security = "reality";
      realitySettings = {
        serverName = hubSni;
        fingerprint = "firefox";
        publicKey = hubPubKey;
        shortId = "TODO: template";
      };
    };
  };

  wgLocalOutbound = {
    tag = "to-wg";
    protocol = "freedom";
    settings = {
      redirect = "host.containers.internal:51820";
      finalRules = [
        {
          action = "allow";
          network = "udp";
          port = "51820";
        }
      ];
    };
  };

  freedomOutbound = {
    tag = "direct";
    protocol = "freedom";
  };

  routing = lib.optional (!isHub) { # should be before mkWgRouting
    inboundTag = wgLocalInbound.tag;
    outboundTag = hubOutbound.tag;
  } ++ [
    (mkWgRouting (builtins.trace ("Mesh clients routing via xray: ${toString wgClients}") wgClients))
  ] ++ [
    {
      user = map (client: client.username) scfg.vlessClients;
      outboundTag = freedomOutbound.tag;
    }
  ];

  inbounds =
    []
    ++ (lib.optional scfg.enableVlessInbound realityInbound)
    ++ (lib.optional (!isHub) wgLocalInbound);

  outbounds = [
    {
      tag = "blocked";
      protocol = "blackhole";
    }
  ] ++ [freedomOutbound] ++ (lib.optional isHub wgLocalOutbound) ++ (lib.optional (!isHub) hubOutbound);
in
  assert inbounds != []; # At least 1 inbound should present

    {
      api = {
        services = [
          "HandlerService"
          "LoggerService"
          "StatsService"
        ];
        tag = "api";
      };
      log = {
        access = "/var/log/xray/access.log";
        error = "/var/log/xray/error.log";
        loglevel =
          if verbose
          then "debug"
          else "warning";
      };
      inherit inbounds;
      inherit outbounds;
      routing.rules = routing;
      policy = {
        levels = {
          "0" = {
            handshake = 5; # The handshake time limit when the connection is established, in seconds, the default value is 4, it is recommended to be different from the default value
            connIdle = 284; # Connection idle time limit in seconds, the default value is 300, it is recommended to be different from the default value
            statsUserDownlink = true;
            statsUserUplink = true;
          };
        };
        system = {
          statsInboundDownlink = true;
          statsInboundUplink = true;
          statsOutboundDownlink = true;
          statsOutboundUplink = true;
        };
      };
    }
