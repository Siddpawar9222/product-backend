#!/usr/bin/env bash
# Purpose: Start or restart the production-app systemd service after the new JAR is installed.

set -euo pipefail

SERVICE_NAME="production-app.service"

log() {
  echo "[$(date -u '+%Y-%m-%dT%H:%M:%SZ')] [INFO] $*"
}

err() {
  echo "[$(date -u '+%Y-%m-%dT%H:%M:%SZ')] [ERROR] $*" >&2
}

log "Reloading systemd daemon and starting ${SERVICE_NAME}..."
systemctl daemon-reload

if systemctl is-active --quiet "${SERVICE_NAME}"; then
  log "${SERVICE_NAME} is active; restarting..."
  systemctl restart "${SERVICE_NAME}"
else
  log "${SERVICE_NAME} is not active; starting..."
  systemctl start "${SERVICE_NAME}"
fi

# Verify systemd reports the service as active
if systemctl is-active --quiet "${SERVICE_NAME}"; then
  log "${SERVICE_NAME} started successfully."
else
  err "${SERVICE_NAME} failed to enter active state."
  systemctl status "${SERVICE_NAME}" --no-pager || true
  exit 1
fi
