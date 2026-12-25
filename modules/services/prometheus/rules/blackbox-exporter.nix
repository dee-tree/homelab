{...}: {
  name = "blackbox";
  rules = [
    {
      alert = "ProbeDown";
      expr = "probe_success == 0";
      "for" = "2m";
      labels.severity = "critical";
      labels.category = "service";
      annotations.summary = "{{ $labels.service }} on {{ $labels.host }}/{{ $labels.probe }} is down";
      annotations.description = "Service {{ $labels.service }} is down for several minutes or unavailable at path '{{ $labels.probe }}'";
    }
    {
      alert = "ProbeSlow";
      expr = "probe_duration_seconds > 2";
      "for" = "10m";
      labels.severity = "warning";
      labels.category = "service";
      annotations.summary = "{{ $labels.service }} on {{ $labels.host }}/{{ $labels.probe }} is slow";
      annotations.description = "Response time is {{ $value | humanizeDuration }}";
    }
    {
      alert = "ProbeHttpUnexpectedStatus";
      expr = "probe_http_status_code >= 500";
      "for" = "5m";
      labels.severity = "warning";
      labels.category = "service";
      annotations.summary = "{{ $labels.service }} on {{ $labels.host }}/{{ $labels.probe }} returns HTTP {{ $value }}";
      annotations.description = "Response time is {{ $value | humanizeDuration }}";
    }
    {
      alert = "ProbeTslCertExpiringSoon";
      expr = "(probe_ssl_earliest_cert_expiry - time()) / 86400 < 14";
      "for" = "1h";
      labels.severity = "warning";
      labels.category = "service";
      annotations.summary = "Certificate for {{ $labels.service }} expires in {{ $value | printf \"%.0f\" }} days";
      annotations.description = "Check TLS certificate auto-renewal for {{ $labels.service }} at {{ $labels.host }}";
    }
    {
      alert = "ProbeMissing";
      expr = ''up{job=~"blackbox.*"} == 0'';
      "for" = "5m";
      labels.severity = "critical";
      labels.category = "service";
      annotations.summary = "Blackbox scrape {{ $labels.job }} is failing";
    }
  ];
}
