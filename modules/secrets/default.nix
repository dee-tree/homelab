{
  config,
  lib,
  ...
}: let
  cfg = config.homelab;
  dir = config.homelab.secrets.directory;
  isRoot = username: username == "root";
  services = lib.filterAttrs (_: scfg: scfg.enable && (scfg.secrets or {}) != {}) cfg.services;
  toSops = service: scfg:
    lib.mapAttrs' (secname: secfg:
      lib.nameValuePair "${service}/${secname}" {
        sopsFile = dir + "/${service}.yaml";
        key = secfg.key;
        mode = secfg.mode;
      })
    scfg.secrets;
  merged = items: lib.mkMerge (lib.mapAttrsToList toSops items);

  username = user: cfg.users.${user}.name;

  rootServices = lib.filterAttrs (_: scfg: isRoot scfg.runtimeUser) services;
  userServices = lib.filterAttrs (_: scfg: !isRoot scfg.runtimeUser) services;
  users = lib.unique (lib.mapAttrsToList (_: scfg: username scfg.runtimeUser) userServices);
in {
  config = {
    sops.secrets = merged rootServices;
    home-manager.users = lib.mkMerge [
      (lib.genAttrs users (user: {
        sops.secrets = merged (lib.filterAttrs (_: scfg: (username scfg.runtimeUser) == user) userServices);
      }))
      # {
      #   ${cfg.users.worker.name}.sops.secrets."xray/uuid" = {
      #     sopsFile = dir + "/xray.uuid.yaml";
      #     key = "uuid";
      #     mode = "0400";
      #   };
      # }
    ];
    assertions =
      lib.mapAttrsToList (service: _: {
        assertion = builtins.pathExists (dir + "/${service}.yaml");
        message = "homelab.services.${service} declares secrets but ${service}.yaml is missing";
      })
      services;
  };
}
