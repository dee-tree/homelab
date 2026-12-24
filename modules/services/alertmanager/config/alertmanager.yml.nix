{
  config,
  hostConfig,
  lib,
  ...
}: let
  ntfyBase = "http://ntfy:2586";
  ntfyTokenFile = "/secrets/ntfy-token";

  ntfyHeaders = let
    resolved = "✅";
    critical = "☣️";
    warning = "⚠️";
    info = "🎙️";
  in {
    X-Template = { values = ["yes"]; };
    X-Markdown = { values = ["yes"]; };

    X-Title = {
      values = [
        ''{{if eq .status "resolved"}}${resolved}{{else if eq .commonLabels.severity "critical"}}${critical}{{else if eq .commonLabels.severity "warning"}}${warning}{{else}}${info}{{end}} {{or .commonLabels.host "homelab"}} · {{or .commonAnnotations.title .commonLabels.alertname}}''
      ];
    };
    X-Message = {
      values = [
        ''{{range .alerts}}{{if eq .labels.severity "digest"}}{{.annotations.summary}}{{"\n"}}{{"\n"}}{{.annotations.description}}{{"\n"}}{{else}}- {{if eq .status "resolved"}}✅ resolved{{else}}🔥 firing{{end}}{{with .labels.instance}} `{{.}}`{{end}}: {{.annotations.summary}}{{with .annotations.description}} — {{.}}{{end}}{{with .generatorURL}} ([graph]({{.}})){{end}}{{"\n"}}{{end}}{{end}}''
      ];
    };
    X-Priority = {
      values = [
        ''{{if eq .status "resolved"}}1{{else if eq .commonLabels.severity "digest"}}1{{else if eq .commonLabels.severity "critical"}}5{{else if eq .commonLabels.severity "warning"}}3{{else}}2{{end}}''
      ];
    };
    X-Tags = {
      values = [
        ''{{if eq .status "resolved"}}white_check_mark{{else if eq .commonLabels.severity "critical"}}rotating_light{{else if eq .commonLabels.severity "warning"}}warning{{else}}information_source{{end}}''
      ];
    };
    X-Click = { values = ["https://${hostConfig.services.grafana.subdomain}.${hostConfig.domain}/"]; };
  };
in
{
  route = {
    # Default receiver
    receiver = "ntfy-default";
    group_by = ["alertname" "host"];
    group_wait = "30s";
    group_interval = "5m";
    repeat_interval = "12h";
    routes = [
      {
        matchers = [''severity="watchdog"''];
        receiver = "null";
      }
      {
        matchers = [''severity="critical"''];
        receiver = "ntfy-critical";
      }
      {
        matchers = [''severity="digest"''];
        receiver = "ntfy-digest";
        group_wait = "0s";
        group_interval = "1m";
        repeat_interval = "24h";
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
          http_config.http_headers = ntfyHeaders;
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
          http_config.http_headers = ntfyHeaders;
        }
      ];
    }
    {
      name = "ntfy-digest";
      webhook_configs = [
        {
          url = "${ntfyBase}/homelab-digest?template=alertmanager&priority=1";
          send_resolved = false;
          http_config.authorization.credentials_file = ntfyTokenFile;
          http_config.http_headers = ntfyHeaders;
        }
      ];
    }
  ];
}
