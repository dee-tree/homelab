{
  cfg,
  scfg,
  lib,
  pkgs,
  ...
}: let
  isHub = cfg.mesh.hub == cfg.hostname;
  wgConfig = pkgs.writeTextDir "wg0.conf" (import ./config/hub.conf.nix {
    inherit cfg scfg lib;
  });
in {
  environment.etc."sysctl.d/90-mesh.conf".text = ''
    net.ipv4.ip_forward = ${
      if isHub
      then "1"
      else "0"
    }  # only if peers will forward through the hub
  '';

  # TODO: extract ens3 into config
  environment.etc."nftables.d/mesh-nat.nft".text = ''
      table ip mesh_nat {
        chain postrouting {
          type nat hook postrouting priority srcnat; policy accept;
          ip saddr ${cfg.mesh.subnet} oifname "ens3" masquerade
        }
      }
    '';

  systemd.services.wg-mesh = {
    wantedBy = ["system-manager.target"];
    after = ["network-online.target"];
    path = [pkgs.wireguard-tools pkgs.iproute2];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      Restart = "on-failure";
      RestartSec = 5;
      # LoadCredential = "wg-key:${scfg.secrets.wgPrivateKey}";
      # ExecStartPre = render;
      ExecStart = "${pkgs.wireguard-tools}/bin/wg-quick up ${wgConfig}/wg0.conf";
      ExecStop = "${pkgs.wireguard-tools}/bin/wg-quick down ${wgConfig}/wg0.conf";
    };
  };
  systemd.services.nat-mesh = {
      description = "Mesh NAT and forwarding rules";
      wantedBy = [ "system-manager.target" ];
      after = [ "network-online.target" "ufw.service" ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = [
          "${pkgs.systemd}/lib/systemd/systemd-sysctl"
          "${pkgs.nftables}/bin/nft -f /etc/nftables.d/mesh-nat.nft"
          "/usr/sbin/ufw route allow in on wg0 out on ens3" # TODO: ens3 to config
        ];
        ExecStop = [
          "-${pkgs.nftables}/bin/nft delete table ip mesh_nat"
        ];
      };
    };
}
