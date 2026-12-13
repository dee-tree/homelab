{
  config,
  lib,
  pkgs,
  ...
}: let
  web = config.homelab.services.grafana.endpoints.web;
  ruleset = pkgs.writeText "grafana.nft" ''
    add table inet grafana
    delete table inet grafana

    table inet grafana {
      chain input {
        iifname "lo" tcp dport ${toString web.hostPort} accept
        tcp dport ${toString web.hostPort} drop
      }
    }
  '';
in {
  systemd.services.grafana-firewall = {
    description = "Firewall rules for grafana";
    wantedBy = ["system-manager.target"];
    after = ["network-pre.target"];
    before = ["network.target"];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${pkgs.nftables}/bin/nft -f ${ruleset}";
      ExecReload = "${pkgs.nftables}/bin/nft -f ${ruleset}";
      ExecStop = "${pkgs.nftables}/bin/nft delete table inet grafana";
    };
  };
}
