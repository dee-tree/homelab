{
  cfg,
  subnet,
  ...
}: let
  port = 9100;
  rule = "-i %i -s ${subnet} -p tcp --dport ${toString port} -j ACCEPT";
in {
  enable = cfg.services.node-exporter.enable;
  description = "Allow access to node-exporter from overlay";
  postUp = [
    "iptables -I INPUT 1 ${rule}"
  ];
  postDown = [
    "iptables -D INPUT ${rule}"
  ];
}
