{
  tags,
  isHub,
  ...
}: {
  enable = !isHub;
  priority = 10; # Should be before overlay clients routing (mkWgRouting)
  rules = [
    {
      inboundTag = tags.inbound.wireguard;
      outboundTag = tags.outbound.vless-hub;
    }
  ];
}
