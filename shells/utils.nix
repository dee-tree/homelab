{pkgs}:
with pkgs; [
  coreutils
  age
  sops
  jq

  # extras for generation
  openssl
  wireguard-tools
  xray
]
