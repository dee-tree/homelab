{lib, hostConfig, ...}: let
  oneAndHalfDays = {
    duration = 3600 * (24 + 12);
    text = "one and half days";
  };
  duration = oneAndHalfDays.duration;
in {
  name = "backups";
  rules =
    # it's a list: [ ]
    lib.optional hostConfig.services.restic.enable {
      alert = "BackupStale";
      expr = ''time() - backup_last_success_timestamp_seconds > ${toString duration}'';
      labels.severity = "critical";
      labels.category = "backup";
      annotations.summary = "Backup stale: {{ $labels.repo }}";
      annotations.description = "Repo {{ $labels.repo }} has had no snapshots from {{ $labels.host }} for more than ${oneAndHalfDays.text}";
    } ++ lib.optional hostConfig.services.restic.enable
    {
      alert = "BackupServiceExporterStale";
      expr = ''time() - backup_export_last_success_timestamp_seconds > ${toString duration}'';
      labels.severity = "critical";
      labels.category = "backup";
      annotations.summary = "Backup stale: {{ $labels.service }} - {{ $labels.repo }}";
      annotations.description = "{{ $labels.service }}'s not being exporting backup data for {{ $labels.repo }} repo at {{ $labels.host }} for more than ${oneAndHalfDays.text}";
    };
}
