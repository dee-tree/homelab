{
  cfg,
  lib,
  ...
}: {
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
          url_file = "${secrets}/ntfy-default-url";
          http_config.authorization.credentials_file = "${secrets}/ntfy-token";
        }
      ];
    }
    {
      name = "ntfy-critical";
      webhook_configs = [
        {
          url_file = "${secrets}/ntfy-critical-url";
          http_config.authorization.credentials_file = "${secrets}/ntfy-token";
        }
      ];
    }
  ];
}
