{
  hostConfig,
  scfg,
  lib,
  ...
}: let
  verbose = hostConfig.verbose || scfg.verbose;
in ''
  common:
    log_media: stdout
    log_level: ${ if verbose then "info" else "warning" }
    log_dir: /var/log/crowdsec
  db_config:
    log_level: ${ if verbose then "info" else "warning" }
    use_wal: true
  api:
    server:
      log_level: ${ if verbose then "info" else "warning" }
  prometheus:
    enabled: true
    level: full
    listen_addr: 0.0.0.0
    listen_port: 6060
''
