#!/usr/bin/env bash
# Backup de $HOME a disco local via restic. Corrido por restic-backup.timer (systemd --user).
set -euo pipefail

export RESTIC_REPOSITORY="/mnt/Elements/restic-backup"
export RESTIC_PASSWORD_FILE="$HOME/.config/restic/password"
EXCLUDES="$HOME/.config/restic/excludes.txt"
# Exclusiones privadas (rutas sensibles): fichero local, fuera del repo público de dotfiles.
EXCLUDES_LOCAL="$HOME/.config/restic/excludes.local.txt"
exclude_args=(--exclude-file="$EXCLUDES")
[[ ! -f "$EXCLUDES_LOCAL" ]] || exclude_args+=(--exclude-file="$EXCLUDES_LOCAL")
LOG="${XDG_STATE_HOME:-$HOME/.local/state}/restic/backup.log"
mkdir -p -- "$(dirname -- "$LOG")"

# Keep Restic's stdout/stderr and our status records in one persistent log.
exec >>"$LOG" 2>&1
log() { printf '%s %s\n' "$(date --iso-8601=seconds)" "$*"; }

if ! mountpoint -q /mnt/Elements; then
  log 'event=backup-result status=unavailable operation=mount-check code=75 reason=/mnt/Elements-not-mounted'
  exit 75
fi

log 'event=operation-start operation=backup'
backup_rc=0
restic backup "$HOME" "${exclude_args[@]}" --exclude-caches --one-file-system || backup_rc=$?
if [[ "$backup_rc" -eq 0 ]]; then
  log 'event=backup-result status=success operation=backup code=0'
else
  status=failed
  [[ "$backup_rc" -ne 3 ]] || status=partial
  log "event=backup-result status=$status operation=backup code=$backup_rc retention=skipped"
  exit "$backup_rc"
fi

log 'event=operation-start operation=forget-prune'
retention_rc=0
restic forget --keep-weekly 8 --keep-monthly 12 --keep-yearly 2 --prune || retention_rc=$?
if [[ "$retention_rc" -ne 0 ]]; then
  log "event=backup-result status=failed operation=forget-prune code=$retention_rc"
  exit "$retention_rc"
fi
log 'event=backup-result status=success operation=complete code=0'
