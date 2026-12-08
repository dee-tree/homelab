{
  enable ? true,
  user,
  uid,
  gid ? uid,
  subIdStart,
  homeModule
}: {
  config,
  fleet,
  derived,
  lib,
  pkgs,
  ...
}:
# arguments are supplied by system-manager
{
  users.groups.${user} = {
    inherit gid;
  };

  users.users.${user} = {
    inherit uid enable;
    group = user;
    isSystemUser = true;

    home = lib.mkDefault "/var/lib/${user}";
    createHome = true;
    linger = enable;

    # Reserve a non-overlapping range on this host.
    subUidRanges = [
      {
        startUid = subIdStart;
        count = 65536;
      }
    ];

    subGidRanges = [
      {
        startGid = subIdStart;
        count = 65536;
      }
    ];
  };

  security.wrappers = {
    newuidmap = {
      source = "${pkgs.shadow.out}/bin/newuidmap";
      setuid = true;
      owner = "root";
      group = "root";
    };
    newgidmap = {
      source = "${pkgs.shadow.out}/bin/newgidmap";
      setuid = true;
      owner = "root";
      group = "root";
    };
  };

  home-manager.users.${user} = {
    imports = [homeModule];

    # Bridge for passing hostConfig into home-manager module
    _module.args.hostConfig = config.homelab;
    _module.args.fleet = fleet;
    _module.args.derived = derived;

    # Keep this unchanged after initial deployment.
    home.stateVersion = "26.05";
  };
}
