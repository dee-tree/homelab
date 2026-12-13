{
  fleet,
  hostConfig,
  lib,
  ...
}:
let
scrapeConfigs = builtins.attrNames (
  lib.filterAttrs (_: type: type == "regular") (builtins.readDir ../scrapes)
);

in
{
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

  scrape_configs = lib.concatMap (cfg: import ../scrapes/${cfg} {
    inherit fleet hostConfig lib;
  }) scrapeConfigs;
}
