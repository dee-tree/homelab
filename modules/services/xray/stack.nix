{
  config,
  scfg,
  derived,
  lib,
  pkgs,
  ...
}: let
  geoip = pkgs.fetchurl {
    url = "https://github.com/runetfreedom/russia-v2ray-rules-dat/releases/download/202612231042/geoip.dat";
    hash = "sha256-znCb1cQYIKabi12JWF5oHnnHDRCnT4SptORjCLIg1lM=";
  };
  geosite = pkgs.fetchurl {
    url = "https://github.com/runetfreedom/russia-v2ray-rules-dat/releases/download/202612231042/geosite.dat";
    hash = "sha256-mP8h3o/Iq6DO1G4FXATA4lmVf7pox8nhDXF/aNo/sx0=";
  };

  assets = pkgs.runCommand "xray-assets" {} ''
    mkdir -p $out
    cp ${geoip}   $out/geoip.ru.dat
    cp ${geosite} $out/geosite.ru.dat
    # to add extra rules, put it to $out/extra and refer to it via 'ext:extra.dat:tag'.
  '';
in {
  main = {
    volumes = [
      "${config.sops.templates."xray-config.json".path}:/etc/xray/config.json:ro"
      "${assets}:/usr/local/share/xray:ro"
      "/var/log/xray:/var/log/xray"
    ];
    network = [
      "revproxy.network"
    ];
    ports = lib.optional (!derived.mesh.isHub) "127.0.0.1:51821:51821/udp";
    extraConfig = {
      Container = lib.mkIf (scfg.enableVlessInbound) {
        HealthCmd = "nc -z 127.0.0.1 ${toString 443}";
      };
      Unit = {
        Requires = ["sops-nix.service"];
        After = ["sops-nix.service"];
      };
    };
  };
}
