{ hostConfig, ... }:
assert (hostConfig.services.alertmanager.enable or false) || throw "Alertmanager should be available for prometheus, otherwise consider rewriting scraping";
[
  {
    job_name = "alertmanager";
    static_configs = [
      {
        targets = ["alertmanager:9093"];
        labels.host = hostConfig.hostname;
      }
    ];
  }
]
