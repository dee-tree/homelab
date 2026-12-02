{
  config,
  lib,
  pkgs,
  ...
}: let
  ruleset = pkgs.writeText "ntfy.nft" ''
    add table inet ntfy
    delete table inet ntfy

    table inet ntfy {
      chain input {
        iifname "lo" tcp dport 2586 accept
        tcp dport 2586 drop
      }
    }
  '';
in {
  systemd.services.ntfy-firewall = {
    description = "Firewall rules for ntfy";
    wantedBy = ["system-manager.target"];
    after = ["network-pre.target"];
    before = ["network.target"];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${pkgs.nftables}/bin/nft -f ${ruleset}";
      ExecReload = "${pkgs.nftables}/bin/nft -f ${ruleset}";
      ExecStop = "${pkgs.nftables}/bin/nft delete table inet ntfy";
    };
  };
}
