{ repo, exporters, hostname, collectorDir, lib, pkgs}: let
  serviceLines = lib.concatMapStringsSep "\n" (name: let
    exportPath = exporters.${name}.backup.exporter.exportRelativePath;
  in ''
    # metric on service backup exporter last dump into staging
    mtime=$(stat -L -c %Y "${exportPath}/current")
    printf 'backup_export_last_success_timestamp_seconds{%s,service="${name}"} %s\n' "$base" "$mtime"
  '') (builtins.attrNames exporters);
in pkgs.writeShellApplication {
  name = "metric-backup-last-success-${repo}";
  runtimeInputs = [pkgs.coreutils];
  text = ''
    base='host="${hostname}",repo="${repo}"'
    file="${collectorDir}/backup_last_success_${repo}.prom"
    tmp=$(mktemp "$file.XXXXXX") # not going into node-exporter due to suffix
    {
      echo '# TYPE backup_last_success_timestamp_seconds gauge'
      printf 'backup_last_success_timestamp_seconds{%s} %s\n' "$base" "$(date +%s)"
      echo '# TYPE backup_export_last_success_timestamp_seconds gauge'
      ${serviceLines}
    } > "$tmp"
    chmod 0644 "$tmp"
    mv "$tmp" "$file"
  '';
}
