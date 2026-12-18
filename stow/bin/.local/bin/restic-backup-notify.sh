#!/usr/bin/env bash
set -u

LOG="${XDG_STATE_HOME:-$HOME/.local/state}/restic/backup.log"
unit=${1:-restic-backup.service}
result='Restic terminó con error; consulta el log persistente.'
if [[ -r "$LOG" ]]; then
  latest=$(sed -n '/event=backup-result /p' "$LOG" | tail -n 1)
  [[ -z "$latest" ]] || result=${latest#*event=backup-result }
fi

# OnFailure runs in the user manager and may not inherit the graphical session.
# In that case the backup log remains the durable, queryable failure record.
if [[ -n "${DISPLAY:-}" && -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]] \
  && command -v notify-send >/dev/null 2>&1 \
  && command -v pgrep >/dev/null 2>&1 \
  && pgrep -x dunst >/dev/null 2>&1; then
  notify-send -u critical -a Restic "Restic: $unit falló" "$result" || true
fi

exit 0
