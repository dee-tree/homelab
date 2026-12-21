{ lib,...}: ''
  prometheus:
    enabled: true
    listen_addr: 0.0.0.0
    listen_port: 6060
    level: full
''
