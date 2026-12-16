{
  scfg,
  ...
}: {
  postUp = [
    # load PrivateKey on PostUp; this allows to avoid storing it in nix store unencrypted
    "wg set %i private-key ${scfg.secrets.private_key.path}"
  ];
}
