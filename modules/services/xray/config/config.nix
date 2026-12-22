{
  lib,
  cfg,
  fleet,
  derived,
  privateKey
}: let
  scfg = cfg.services.xray;
  verbose = cfg.verbose || scfg.verbose;
  isHub = derived.mesh.isHub;
  tags = import ./tags.nix;

  rules = let
    inboundFiles = lib.attrNames (lib.filterAttrs (name: type: type == "regular") (builtins.readDir ./inbounds));
    inboundGroups = builtins.filter (r: r.enable or true) (map (name: import (./inbounds/${name}) {
      inherit cfg scfg fleet derived privateKey verbose isHub tags lib;
    }) inboundFiles);
    
    outboundFiles = lib.attrNames (lib.filterAttrs (name: type: type == "regular") (builtins.readDir ./outbounds));
    outboundGroups = builtins.filter (r: r.enable or true) (map (name: import (./outbounds/${name}) {
      inherit cfg scfg fleet derived privateKey verbose isHub tags lib;
    }) outboundFiles);
    
    routingFiles = lib.attrNames (lib.filterAttrs (name: type: type == "regular") (builtins.readDir ./routing));
    routingGroups = builtins.filter (r: r.enable or true) (map (name: import (./routing/${name}) {
      inherit cfg scfg fleet derived privateKey verbose isHub tags lib;
    }) routingFiles);
  in {
    inbounds = builtins.concatLists (map (r: r.inbounds or []) inboundGroups);
    outbounds = builtins.concatLists (map (r: r.outbounds or []) outboundGroups);
    routing.rules = builtins.concatLists (map (r: r.rules or []) (lib.sortOn (r: r.priority) routingGroups));
  };
in
  assert rules.inbounds != []; # At least 1 inbound should present

    {
      api = {
        services = [
          "HandlerService"
          "LoggerService"
          "StatsService"
        ];
        tag = "api";
      };
      log = {
        access = "/var/log/xray/access.log";
        error = "/var/log/xray/error.log";
        loglevel =
          if verbose
          then "debug"
          else "warning";
      };
      inherit (rules) inbounds outbounds;
      routing.rules = rules.routing.rules;
      policy = {
        levels = {
          "0" = {
            handshake = 7; # The handshake time limit when the connection is established, in seconds, the default value is 4, it is recommended to be different from the default value
            connIdle = 476; # Connection idle time limit in seconds, the default value is 300, it is recommended to be different from the default value
            statsUserDownlink = true;
            statsUserUplink = true;
          };
        };
        system = {
          statsInboundDownlink = true;
          statsInboundUplink = true;
          statsOutboundDownlink = true;
          statsOutboundUplink = true;
        };
      };
    }
