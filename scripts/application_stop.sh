#!/usr/bin/env bash
# Purpose: Gracefully stop the running production-app systemd service before installing a new version.

set -euo pipefail

SERVICE_NAME="production-app.service"

log() {
  echo "[$(date -u '+%Y-%m-%dT%H:%M:%SZ')] [INFO] $*"
}

err() {
  echo "[$(date -u '+%Y-%m-%dT%H:%M:%SZ')] [ERROR] $*" >&2
}

log "Checking status of ${SERVICE_NAME}..."

# Only attempt to stop if the systemd unit exists and is active
if systemctl list-unit-files "${SERVICE_NAME}" >/dev/null 2>&1; then
  if systemctl is-active --quiet "${SERVICE_NAME}"; then
    log "Stopping ${SERVICE_NAME} gracefully..."
    systemctl stop "${SERVICE_NAME}"
    log "${SERVICE_NAME} stopped successfully."
  else
    log "${SERVICE_NAME} is already stopped."
  fi
else
  log "${SERVICE_NAME} unit not found; skipping stop (first-time setup or unmanaged)."
fi
