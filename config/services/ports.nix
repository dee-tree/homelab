# This file declares host ports allocation scheme for the services.
{
  # 20_000
  # monitoring stack
  prometheus = 20011;
  node-exporter = 20012;
  blackbox-exporter = 20013;
  grafana = 20014;
  alertmanager = 20015;

  # 20_100
  # prometheus exporters
  crowdsec.metrics = 20101;
  crowdsec.metrics-firewall-bouncer = 20102;

  # 21_000
  # services
  crowdsec.lapi = 21011;
  radicale = 21021;
  obsidian-livesync = 21031;
  librechat = 21041;
  paperless = 21051;
}
