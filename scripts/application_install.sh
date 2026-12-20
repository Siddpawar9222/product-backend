#!/usr/bin/env bash
set -euo pipefail

APP_DIR="/opt/production-app"
BACKUP_JAR="${APP_DIR}/backup/application.jar.bak"
TARGET_JAR="${APP_DIR}/application.jar"
STAGED_JAR="/tmp/codedeploy-backend/application.jar"

log() {
  echo "[$(date -u '+%Y-%m-%dT%H:%M:%SZ')] [backend:application_install] $*"
}

if [[ ! -f "${STAGED_JAR}" ]]; then
  log "ERROR: Staged JAR not found at ${STAGED_JAR}"
  exit 1
fi

if [[ -f "${TARGET_JAR}" ]]; then
  log "Backing up existing application.jar to ${BACKUP_JAR}..."
  cp -f "${TARGET_JAR}" "${BACKUP_JAR}"
  chown appuser:appuser "${BACKUP_JAR}"
  chmod 500 "${BACKUP_JAR}"
fi

log "Installing new application.jar to ${TARGET_JAR}..."
install -o appuser -g appuser -m 500 "${STAGED_JAR}" "${TARGET_JAR}"
rm -rf /tmp/codedeploy-backend

log "Application JAR installed successfully."
