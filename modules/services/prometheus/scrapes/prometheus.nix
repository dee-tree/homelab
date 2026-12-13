{ hostConfig, ... }: [
  {
    job_name = "prometheus";
    static_configs = [
      {
        targets = ["prometheus:9090"];
        labels.host = hostConfig.hostname;
      }
    ];
  }
]
