{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";

    system-manager = {
      url = "github:numtide/system-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    secrets = {
      # Ensure ssh key is grant for github and repo is available.
      # Otherwise, override the input in CLI: `--override-input secrets <url>`
      url = "git+ssh://git@github.com/dee-tree/homelab.secrets.git";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    self,
    nixpkgs,
    flake-utils,
    system-manager,
    home-manager,
    secrets,
    sops-nix,
    ...
  }: let
    inherit (nixpkgs) lib;

    hostnames = builtins.attrNames (
      lib.filterAttrs (_: type: type == "directory") (builtins.readDir ./config/hosts)
    );
    # all hosts enumeration
    # instances = lib.unique (hostnames ++ builtins.attrNames configModule);
    instances = hostnames;
    fleet = import ./config {
      inherit lib;
      privateConfig = secrets.configModule;
    };

    mkHost = hostname:
      if !(builtins.elem hostname hostnames)
      then throw "homelab: host '${hostname}' is not declared (expected hosts/${hostname}/)"
      else
        system-manager.lib.makeSystemConfig {
          modules = [
            sops-nix.nixosModules.sops
            home-manager.nixosModules.home-manager
            self.systemModules.homelab
            ./shells/system.nix
            fleet.hostModule
            ({...}: {
              nixpkgs.hostPlatform = fleet.fleet.${hostname}.system;
              homelab = fleet.fleet.${hostname};
            })
            {
              home-manager.users.worker.imports = [
                sops-nix.homeManagerModules.sops
              ];
              home-manager.users.homelab-backup.imports = [
                sops-nix.homeManagerModules.sops
              ];
              home-manager.users.monitoring.imports = [
                sops-nix.homeManagerModules.sops
              ];
            }
            # args
            { _module.args.fleet = fleet.fleet; }
            { _module.args.derived = fleet.fleet.${hostname}.derived; }
          ];
        };
  in
    rec {
      inherit fleet;
      systemModules.homelab = ./modules;
      # For each host, declare system with system-manager
      systemConfigs = lib.genAttrs instances mkHost;

      # Exposed for nix eval
      hostConfig =
        builtins.mapAttrs
        (_host: system: system.config.homelab)
        systemConfigs;
    }
    // import ./shells {
      inherit lib nixpkgs flake-utils;
      inherit (self.fleet) fleet;
      inherit (self) systemConfigs;
    }
    // import ./lib {
      inherit lib nixpkgs;
      inherit (self.fleet) fleet;
      inherit (self) systemConfigs;
    };
}
