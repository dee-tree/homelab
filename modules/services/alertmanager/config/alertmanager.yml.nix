{
  config,
  hostConfig,
  lib,
  ...
}: let 
  ntfyBase = "http://ntfy:2586";
  ntfyTokenFile = "/secrets/ntfy-token";
in {
  route = {
    receiver = "ntfy-default";
    group_by = ["alertname" "host"];
    group_wait = "30s";
    group_interval = "5m";
    repeat_interval = "4h";
    routes = [
      {
        matchers = [''severity="watchdog"''];
        receiver = "null";
      }
      {
        matchers = [''severity="critical"''];
        receiver = "ntfy-critical";
      }
    ];
  };
  inhibit_rules = [
    {
      source_matchers = [''alertname="HostUnreachable"''];
      target_matchers = [''alertname=~"ServiceUnavailable|DiskAlmostFull|SystemdUnitFailed"''];
      equal = ["host"];
    }
  ];
  receivers = [
    {name = "null";}
    {
      name = "ntfy-default";
      webhook_configs = [
        {
          url = "${ntfyBase}/homelab-alerts?template=alertmanager";
          send_resolved = true;
          http_config.authorization.credentials_file = ntfyTokenFile;
        }
      ];
    }
    {
      name = "ntfy-critical";
      webhook_configs = [
        {
          url = "${ntfyBase}/homelab-critical?template=alertmanager&priority=5";
          send_resolved = true;
          http_config.authorization.credentials_file = ntfyTokenFile;
        }
      ];
    }
  ];
}
