{tags, ...}: {
  # NOTE: TODO: this outbound should be declared on top of other outbounds to be a default if rules not match.
  enable = true;
  outbounds = [
    {
      tag = tags.outbound.block;
      protocol = "blackhole";
    }
  ];
}
