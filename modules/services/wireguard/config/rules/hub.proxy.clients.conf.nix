{
  cfg,
  isHub,
  ...
}: let
  clientsProxyRule = "-i %i -o %i -s 10.100.2.0/24 -j ACCEPT";
  clientsProxyBackRule = "-i %i -o %i -d 10.100.2.0/24 -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT";
in {
  enable = isHub;
  description = "Allows sending packets to internet";
  postUp = [
    "ip rule add from ${cfg.mesh.hosts.flamingo.internalIp} lookup 100 pref 200 2>/dev/null || true"
    "ip route add default via ${cfg.mesh.hosts.deedaddy.internalIp} dev %i table 100"
    "iptables -A FORWARD ${clientsProxyRule}"
    "iptables -A FORWARD ${clientsProxyBackRule}"
  ];
  postDown = [
    "iptables -D FORWARD ${clientsProxyBackRule}"
    "iptables -D FORWARD ${clientsProxyRule}"
    "ip route del default via ${cfg.mesh.hosts.deedaddy.internalIp} dev %i table 100"
    "ip rule del from ${cfg.mesh.hosts.flamingo.internalIp} lookup 100 pref 200 || true"
  ];
}
