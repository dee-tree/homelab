{
  cfg,
  fleet,
  scfg,
  isHub,
  # hubFleet,
  tags,
  ...
}: let
  hubSni = builtins.head fleet.${cfg.mesh.hub}.derived.services.xray.maskingSni;
  hubPubKey = fleet.${cfg.mesh.hub}.services.xray.publicKey;
  hubAddress = fleet.${cfg.mesh.hub}.domain;

  hubOutbound = {
    tag = tags.outbound.vless-hub;
    protocol = "vless";
    settings = {
      vnext = [
        {
          address = hubAddress;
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
        serverName = hubSni;
        fingerprint = "firefox";
        publicKey = hubPubKey;
        shortId = scfg.sid;
      };
    };
  };
in {
  enable = !isHub;
  outbounds = [hubOutbound];
}
