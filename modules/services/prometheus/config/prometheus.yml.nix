{
  fleet,
  hostConfig,
  lib,
  ...
}: {
  global = {
    scrape_interval = "30s";
    evaluation_interval = "30s";
    external_labels = {
      monitoring_cluster = "homelab";
      replica = hostConfig.hostname;
    };
  };
  rule_files = ["/etc/prometheus/rules.yml"];
  alerting = {
    alert_relabel_configs = [
      # For merging alerts from multiple prometheus instances, unique labels should be removed.
      {
        action = "labeldrop";
        regex = "replica";
      }
    ];
    alertmanagers = [
      {
        static_configs = [
          { targets = [ "alertmanager:9093" ]; }
        ];
      }
    ];
  };

  scrape_configs = import ../scrapes/node-exporter.nix {
    inherit fleet hostConfig lib;
  };
}
