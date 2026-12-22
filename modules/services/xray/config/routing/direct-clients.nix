{
  scfg,
  tags,
  ...
}: {
  # enable = true;
  priority = 30;
  rules = [
    {
      user = map (client: client.username) scfg.vlessClients;
      outboundTag = tags.outbound.direct;
    }
  ];
}
