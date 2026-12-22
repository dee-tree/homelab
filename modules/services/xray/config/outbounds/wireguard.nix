{isHub, tags, ...}: let
  wgLocalOutbound = {
    tag = tags.outbound.wireguard;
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
in {
  enable = isHub;
  outbounds = [wgLocalOutbound];
}
