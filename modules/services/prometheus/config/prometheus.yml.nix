{cfg, lib, ...}:
{
  global = {
    scrape_interval = "30s";
    evaluation_interval = "30s";
    external_labels = {
      monitoring_cluster = "homelab";
      replica = cfg.hostname;
    };
  };
  rule_files = [ "/etc/prometheus/rules.yml" ];
  alerting = {
    alert_relabel_configs = [
      # For merging alerts from multiple prometheus instances, unique labels should be removed.
      { action = "labeldrop"; regex = "replica"; }
    ];
    alertmanagers = [
      { 
        static_configs = [
          { targets = TODO: "TODO: TARGETS CONFIG"; }
        ];
      }
    ];
  };
}
