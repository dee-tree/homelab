{...}: {
  name = "availability";
  rules = [
    {
      alert = "HostUnreachable";
      expr = ''up{job="node"} == 0'';
      "for" = "1m";
      labels.severity = "critical";
      annotations.summary = "{{ $labels.host }} is unreachable";
    }
    {
      alert = "ServiceUnavailable";
      expr = "probe_success == 0";
      "for" = "2m";
      labels.severity = "critical";
      annotations.summary = "{{ $labels.service }} on {{ $labels.host }} is failing";
    }
  ];
}
