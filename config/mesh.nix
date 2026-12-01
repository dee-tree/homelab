{
  enable = true; # Could be configured per-host
  hub = "deelime";
  # lib.last (lib.splitString "/" mesh.subnet)
  subnet = "10.100.0.0/16";
  hosts = {
    deelime = {
      internalIp = "10.100.0.1";
      wgPubKey = "TO5MxVwN802lXtqbdZHaA6YbZnbJJsE6O6bWtK6IbEo=";
      vlessPubKey = "...??"; # TODO: add with sops
    };
    deeberry = {
      internalIp = "10.100.1.1";
      wgPubKey = "NDsqH6MBiuWYuJ5zXu3PwABoMHUiJSoDP7HVogDnuEc="; # TODO: replace with real value after secrets
      vlessPubKey = "...";
    };
    hawk = {
      internalIp = "10.100.1.2";
      wgPubKey = "oYcM8wjdsuVty8T/q7L04I7yWAovPJsLc6qLOziDOjs="; # TODO: replace with real value after secrets
      vlessPubKey = "...";
    };
    #  TODO: add nodes
  };
}
