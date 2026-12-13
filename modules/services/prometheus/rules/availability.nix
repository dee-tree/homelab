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
  ];
}
