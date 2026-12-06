{
  config,
  hostConfig,
  lib,
  ...
}: let
  ntfyBase = "http://ntfy:2586";
  ntfyTokenFile = "/secrets/ntfy-token";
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
          http_config.http_headers = {
            X-Template = { values = ["yes"]; };
            X-Title =    { values = [''{{if eq .status "resolved"}}resolved: {{end}}[{{or .commonLabels.host "homelab"}}] {{.commonLabels.alertname}}'']; };
            X-Message =  { values = [''{{range .alerts}}{{if eq .status "resolved"}}Issue resolved: {{end}}{{.annotations.summary}}{{"\n"}}{{end}}'']; };
            X-Priority = { values = [''{{if eq .status "resolved"}}2{{else if eq .commonLabels.severity "critical"}}5{{else if eq .commonLabels.severity "warning"}}4{{else}}3{{end}}'']; };
            X-Tags =     { values = ["prometheus"]; };
          };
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
          http_config.http_headers = {
            X-Template = { values = ["yes"]; };
            X-Title =    { values = [''{{if eq .status "resolved"}}resolved: {{end}}[{{or .commonLabels.host "homelab"}}] {{.commonLabels.alertname}}'']; };
            X-Message =  { values = [''{{range .alerts}}{{if eq .status "resolved"}}Issue resolved: {{end}}{{.annotations.summary}}{{"\n"}}{{end}}'']; };
            X-Priority = { values = [''{{if eq .status "resolved"}}2{{else if eq .commonLabels.severity "critical"}}5{{else if eq .commonLabels.severity "warning"}}4{{else}}3{{end}}'']; };
            X-Tags =     { values = ["prometheus"]; };
          };
        }
      ];
    }
  ];
}
