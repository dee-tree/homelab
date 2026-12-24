{lib, hostConfig, ...}: let
  failingLogsThresholdPercents = 20;
in {
  name = "crowdsec";
  rules = [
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
      expr = ''sum(rate(cs_parser_hits_ko_total{job="crowdsec"}[10m])) / clamp_min(sum(rate(cs_parser_hits_total{job="crowdsec"}[10m])), 1) > ${toString (failingLogsThresholdPercents / 100)}'';
      labels.severity = "critical";
      labels.category = "crowdsec";
      annotations.summary = "crowdsec is failing to read more than ${toString failingLogsThresholdPercents}% logs";
      annotations.description = ''It's failure rate is {{ $value }}'';
    }
  ];
}
