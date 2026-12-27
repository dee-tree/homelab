{
  enable = true; # Could be configured per-host
  hub = "deecherry";
  exit = "deedaddy";
  # lib.last (lib.splitString "/" mesh.subnet)
  subnet = "10.100.0.0/16";
  hosts = {
    deecherry = {
      internalIp = "10.100.0.1";
      wgPubKey = "ZraeGT34b3jv+i/P4PUNy/lHJUj5Usakj1BlY8kmXU0=";
      vlessPubKey = "HlKqcT1N076dK5Cq7fxymd2khzQ4_3Wy-j9tS84N0xI";
    };
    deeberry = {
      internalIp = "10.100.1.1";
      wgPubKey = "19MZyeVm5Kvm1I2BZzxAlaIr9ly4YvlwgTXnV898iHg="; # TODO: replace with real value after secrets
      vlessPubKey = "..."; # TODO: deeberry pubKey
    };
    deedaddy = {
      internalIp = "10.100.1.2";
      wgPubKey = "9XgmX6q1YmXeWyaM9BGZHslyvj5XM5JJq1oucgBj3Hk=";
      vlessPubKey = "SwoAOoazrpFjSRG2ilydLBJzdH_yHUWyzGz7jaZdN2A";
    };
    hawk = {
      internalIp = "10.100.2.1";
      wgPubKey = "7LsSp4YQb6dmWBUkU99wlU5z3lITLZdJZQzhMvG10DY=";
      # vlessPubKey = "..."; # Not a spoke
    };
    flamingo = {
      internalIp = "10.100.2.2";
      wgPubKey = "u/I0MsopjjmMzijjWJTFvHMz25TThg5N2FOKKA7u7zU=";
    };
    #  TODO: add nodes
  };
}
