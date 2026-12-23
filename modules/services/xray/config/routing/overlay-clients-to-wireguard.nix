{
  fleet,
  cfg,
  tags,
  lib,
  ...
}: let 

wgClients = lib.attrNames (lib.filterAttrs (hostname: _: builtins.hasAttr hostname fleet && hostname != cfg.hostname) cfg.mesh.hosts);

# Route wg mesh clients to local wireguard destination
mkWgRouting = clients: {
  user = clients;
  network = "udp";
  outboundTag = tags.outbound.wireguard;
};

in {
  # enable = true;
  priority = 20;
  rules = [
    {
      type = "field";
      domain = [ "geosite:category-ru" "domain:ru" "domain:xn--p1ai" ];
      outboundTag = tags.outbound.direct;
    }
    {
      type = "field";
      ip = [ "geoip:ru" ];
      outboundTag = tags.outbound.direct;
    }
    (mkWgRouting (builtins.trace ("Overlay wg clients routing via xray: ${toString wgClients}") wgClients))
  ];
}
