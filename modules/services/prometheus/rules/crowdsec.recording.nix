{lib, hostConfig, ...}: let
in {
  name = "crowdsec-recording";
  interval = "1m";
  rules = [
    {
      record = "crowdsec:bans_per_hour";
      expr = ''sum by (instance) (rate(cs_bucket_overflowed_total{job="crowdsec"}[1h])) * 3600'';
    }
    {
      record = "crowdsec:bans_per_hour:p90_7d";
      expr = ''quantile_over_time(0.9, crowdsec:bans_per_hour[7d] offset 1h)'';
    }
  ];
}
