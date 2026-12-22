{isHub, tags, ...}: let
  wgLocalInbound = {
    tag = tags.inbound.wireguard;
    listen = "0.0.0.0";
    port = 51821;
    protocol = "tunnel";
    settings = {
      rewriteAddress = "host.containers.internal";
      rewritePort = 51820;
      allowedNetwork = "udp";
    };
  };
in {
  enable = !isHub;
  inbounds = [wgLocalInbound];
}
