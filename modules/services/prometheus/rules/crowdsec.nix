{lib, hostConfig, ...}: let
  failingLogsThresholdPercents = 20;
  withDailyDigest = true;
in {
  name = "crowdsec";
  rules = [
    {
      alert = "CrowdsecSSHBruteforceBreach";
      expr = ''sum by (name) (increase(cs_bucket_overflowed_total{job="crowdsec", name=~".*ssh-successful.*"}[10m])) > 0'';
      "for" = "0m";
      labels.severity = "critical";
      labels.category = "security";
      annotations.title = "ssh login after brute forcing";
      annotations.summary = "Security breach! Bad actor gained access via ssh on {{ $labels.host }}";
      annotations.description = ''{{ $labels.scenario }} fired'';
    }
    {
      alert = "CrowdSecCrashLooping";
      expr = ''changes(process_start_time_seconds{job="crowdsec"}[5m]) > 3'';
      labels.severity = "critical";
      labels.category = "crowdsec";
      annotations.summary = "crowdsec agent is restarting repeatedly last 5 minutes";
      annotations.description = ''crowdsec has been restarted {{ printf "%.0f" $value }} times for the last 5 minutes (threshold is 3)'';
    }
    {
      alert = "CrowdsecReadingNoLogs";
      expr = ''sum(rate(cs_reader_hits_total{job="crowdsec"}[15m])) == 0'';
      labels.severity = "critical";
      labels.category = "crowdsec";
      annotations.summary = "crowdsec is reading no logs - check acquisition";
    }
    {
      alert = "CrowdsecParseErrors";
      expr = ''
        sum by (host) (rate(cs_parser_hits_ko_total{job="crowdsec"}[10m]))
        /
        clamp_min(sum(rate(cs_parser_hits_total{job="crowdsec"}[10m])), 1)
        > ${toString (failingLogsThresholdPercents / 100)}
      '';
      labels.severity = "critical";
      labels.category = "crowdsec";
      annotations.title = "crowdsec parse errors";
      annotations.summary = "crowdsec is failing to read more than ${toString failingLogsThresholdPercents}% logs";
      annotations.description = ''Its failure rate is {{ $value | humanizePercentage }}'';
    }
    {
      alert = "CrowdsecNoBouncerPolling";
      expr = ''sum(rate(cs_lapi_route_requests_total{job="crowdsec", path=~"/v1/decisions/stream.*", status="200"}[10m])) == 0'';
      "for" = "10m";
      labels.severity = "critical";
      labels.category = "crowdsec";
      annotations.summary = "No bouncer is pulling decisions from crowdsec LAPI";
      annotations.description = ''Check bouncers (for example crowdsec-firewall-bouncer) on errors'';
    }
    {
      alert = "CrowdsecLapiErrors";
      expr = ''sum(rate(cs_lapi_route_requests_total{job="crowdsec", status="[45].."}[5m])) > 0'';
      "for" = "5m";
      labels.severity = "warning";
      labels.category = "crowdsec";
      annotations.summary = "crowdsec LAPI returning 4xx/5xx responses";
      annotations.description = ''Check crowdsec for errors on bouncers and LAPI'';
    }
    {
      alert = "CrowdsecBanAnomaly";
      expr = ''crowdsec_bans_per_hour > 4 * clamp_min(crowdsec:bans_per_hour:p90_7d, 5)'';
      "for" = "10m";
      labels.severity = "warning";
      labels.category = "crowdsec";
      annotations.summary = "crowdsec ban rate {{ $value | humanize }} bans/h on {{ $labels.host }}";
      annotations.description = ''Current {{ $value | humanize }} bans/h is more than 4x the 7-day 90 percentile'';
    }
  ] ++ lib.optional withDailyDigest {
    alert = "CrowdsecDailyDigest";
    expr = ''
      (sum by (host) (increase(cs_bucket_overflowed_total{job="crowdsec"}[24h])) or on() vector(-1))
      and on() (hour(vector(time()) + 3600) == 7)
    '';
    "for" = "0m";
    labels.severity = "digest";
    labels.category = "crowdsec";
    annotations.title = ''crowdsec daily digest - {{ $labels.host }} {{ with query `vector(time())` }} · {{ (. | first | value | toTime).Format "2006-01-02" }}{{ end }}'';
    annotations.summary = ''crowdsec daily: {{ if lt $value 0.0 }}no data (agent unreachable?){{ else }}{{ $value | humanize }} bans{{ end }}'';
    annotations.description = ''
      {{ with query `topk(3, sum by (name) (increase(cs_bucket_overflowed_total{job="crowdsec"}[24h])))` }} — top: {{ range $i, $s := . }}{{ if $i }}, {{ end }}{{ $s.Labels.name }} ({{ printf "%.0f" $s.Value }}){{ end }}{{ end }}
      · parse errors: {{ with query `sum(rate(cs_parser_hits_ko_total{job="crowdsec"}[24h])) / sum(rate(cs_parser_hits_total{job="crowdsec"}[24h]))` }}{{ . | first | value | humanizePercentage }}{{ else }}0%{{ end }}
      · restarts: {{ with query `changes(process_start_time_seconds{job="crowdsec"}[24h])` }}{{ . | first | value | printf "%.0f" }}{{ else }}0{{ end }}
      · LAPI errors: {{ with query `sum(increase(cs_lapi_route_requests_total{job="crowdsec",status=~"[45].."}[24h]))` }} {{ . | first | value | printf "%.0f" }}{{ else }}0{{ end }}
    '';
  };
}
