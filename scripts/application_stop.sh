#!/usr/bin/env bash
set -euo pipefail

log() {
  echo "[$(date -u '+%Y-%m-%dT%H:%M:%SZ')] [backend:application_stop] $*"
}

if systemctl is-active --quiet production-app.service; then
  log "Stopping production-app.service gracefully..."
  systemctl stop production-app.service
  log "production-app.service stopped."
else
  log "production-app.service is not currently running; skipping stop."
fi
