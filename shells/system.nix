# system-manager module
{pkgs, ...}: let
  doas = import ./lib/doas.nix {inherit pkgs;};
  testNtfyLocal = import ./lib/test-ntfy-local.nix {inherit pkgs;};
in {
  # Exposed as system-level package to the host
  config.environment.systemPackages = [
    doas
    testNtfyLocal
  ];
}
