{
  cfg,
  subnet,
  ...
}: let
  port = cfg.services.obsidian-livesync.endpoints.web.hostPort;
  rule = "-i %i -s ${subnet} -p tcp --dport ${toString port} -j ACCEPT";
in {
  enable = cfg.services.obsidian-livesync.enable;
  description = "Allow access to obsidian from overlay";
  postUp = [
    "iptables -I INPUT 1 ${rule}"
  ];
  postDown = [
    "iptables -D INPUT ${rule}"
  ];
}
