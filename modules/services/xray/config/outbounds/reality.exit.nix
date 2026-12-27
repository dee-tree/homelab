{
  cfg,
  fleet,
  scfg,
  isHub,
  # hubFleet,
  tags,
  ...
}: let
  exitSni = builtins.head fleet.${cfg.mesh.exit}.derived.services.xray.maskingSni;
  exitPubKey = fleet.${cfg.mesh.exit}.services.xray.publicKey;
  exitAddress = fleet.${cfg.mesh.exit}.domain;

  exitOutbound = {
    tag = tags.outbound.vless-deedaddy;
    protocol = "vless";
    settings = {
      vnext = [
        {
          address = exitAddress;
          port = 443;
          users = [
            {
              id = scfg.id;
              encryption = "none";
              flow = "xtls-rprx-vision";
            }
          ];
        }
      ];
    };
    streamSettings = {
      network = "tcp";
      security = "reality";
      realitySettings = {
        serverName = exitSni;
        fingerprint = "firefox";
        publicKey = exitPubKey;
        shortId = scfg.sid;
      };
    };
  };
in {
  enable = isHub;
  outbounds = [exitOutbound];
}
