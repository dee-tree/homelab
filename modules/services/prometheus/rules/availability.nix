{...}: {
  name = "availability";
  rules = [
    {
      alert = "HostUnreachable";
      expr = ''up{job="node"} == 0'';
      "for" = "1m";
      labels.severity = "critical";
      labels.category = "reachability";
      annotations.summary = "{{ $labels.host }} is unreachable";
    }
  ];
}
