{tags, ...}: {
  enable = true;
  outbounds = [
    {
      tag = tags.outbound.direct;
      protocol = "freedom";
    }
  ];
}
