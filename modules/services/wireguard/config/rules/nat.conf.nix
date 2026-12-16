{
  cfg,
  subnet,
  isExit,
  ...
}: let
  rule = "POSTROUTING -s ${subnet} -o ${cfg.wan} -j MASQUERADE";
in {
  enable = isExit;
  postUp = [
    # NATing ethernet access
    "iptables -t nat -A ${rule}"
  ];
  postDown = [
    "iptables -t nat -D ${rule}"
  ];
}
