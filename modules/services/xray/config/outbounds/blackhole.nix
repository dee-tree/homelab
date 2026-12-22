{tags, ...}: {
  enable = true;
  outbounds = [
    {
      tag = tags.outbound.block;
      protocol = "blackhole";
    }
  ];
}
