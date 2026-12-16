{
  cfg,
  isExit,
  ...
}: let
  toWanRule = "-i %i -o ${cfg.wan} -j ACCEPT";
  backFromWanRule = "-i ${cfg.wan} -o %i -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT";
in {
  enable = isExit;
  description = "Allows sending packets to internet";
  postUp = [
    "iptables -I FORWARD 1 ${toWanRule}"
    "iptables -I FORWARD 2 ${backFromWanRule}"
  ];
  postDown = [
    "iptables -D FORWARD ${backFromWanRule}"
    "iptables -D FORWARD ${toWanRule}"
  ];
}
