{
  isHub,
  ...
}: let
  rule = "-p udp --dport 51820 -m comment --comment wireguard -j ACCEPT";
in {
  enable = isHub;
  postUp = [
    "iptables -C INPUT ${rule} || iptables -I INPUT 1 ${rule}"
  ];
  postDown = [
    "iptables -D INPUT ${rule} || true"
  ];
}
