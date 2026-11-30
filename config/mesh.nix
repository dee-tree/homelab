{
  hub = "deelime";
  # lib.last (lib.splitString "/" mesh.subnet)
  subnet = "10.100.0.0/16";
  hosts = {
    deelime = {
      internalIp = "10.100.0.1";
      wgPubKey = "19MZyeVm5Kvm1I2BZzxAlaIr9ly4YvlwgTXnV898iHg="; # TODO: replace with real value after secrets
      vlessPubKey = "...??";
    };
    deeberry = {
      internalIp = "10.100.1.1";
      wgPubKey = "...";
      vlessPubKey = "...";
    };
    #  TODO: add nodes
  };
}
