{...}: {
  runtimeUser = "backup";
  type = "systemd";
  # Restic does backups, it has no persistent storage to be backed up
  backup.exporter.disableWithReason = "Backup tool itself";

  repositories.dummy = {
    enable = false;
    repository = "/tmp/homelab/restic/dummy";
    passwordFile = "${(builtins.toFile "restic-dummy-password" "12345")}";
  };

}
