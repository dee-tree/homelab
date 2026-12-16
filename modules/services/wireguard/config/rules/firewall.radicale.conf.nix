{
  cfg,
  subnet,
  ...
}: let
  port = cfg.services.radicale.endpoints.web.hostPort;
  rule = "-i %i -s ${subnet} -p tcp --dport ${toString port} -j ACCEPT";
in {
  enable = cfg.services.radicale.enable;
  description = "Allow access to radicale from overlay";
  postUp = [
    "iptables -I INPUT 1 ${rule}"
  ];
  postDown = [
    "iptables -D INPUT ${rule}"
  ];
}
