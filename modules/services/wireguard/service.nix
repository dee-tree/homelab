{
  cfg,
  scfg,
  derived,
  lib,
  pkgs,
  ...
}: let
  isHub = derived.mesh.isHub;
  isExit = derived.mesh.isExit;
  confFile = if isHub then ./config/hub.conf.nix else ./config/spoke.conf.nix;
  wgConfig = pkgs.writeTextDir "wg0.conf" (import confFile {
    inherit derived cfg scfg lib isHub isExit;
  });
in
  # TODO: cannot refer to cfg here due to import in outside.
  # assert cfg.mesh.enable || throw "Mesh configuration should be enabled if wireguard is enabled";
  lib.mkIf scfg.enable {
    environment.etc."sysctl.d/90-mesh.conf".text = ''
      net.ipv4.ip_forward = ${
        if isHub || isExit
        then "1"
        else "0"
      } # If considered as exit node
    '';

    systemd.services.wg-mesh = {
      wantedBy = ["system-manager.target"];
      after = ["network-online.target"];
      path = [pkgs.wireguard-tools pkgs.iproute2 pkgs.iptables];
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
  }
