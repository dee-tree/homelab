{...}: {
  runtimeUser = "backup";
  # Restic does backups, it has no persistent storage to be backed up
  backup.exporter.disableWithReason = "Backup tool itself";
}
