#!/usr/bin/env bash
# Purpose: Back up the existing application JAR, install the newly staged JAR to /opt/production-app/application.jar,
#          and enforce secure ownership and permissions for appuser.

set -euo pipefail

APP_DIR="/opt/production-app"
STAGING_JAR="${APP_DIR}/staging/application.jar"
TARGET_JAR="${APP_DIR}/application.jar"
BACKUP_DIR="${APP_DIR}/backup"
BACKUP_JAR="${BACKUP_DIR}/application.jar.bak"
APP_USER="appuser"
APP_GROUP="appuser"

log() {
  echo "[$(date -u '+%Y-%m-%dT%H:%M:%SZ')] [INFO] $*"
}

err() {
  echo "[$(date -u '+%Y-%m-%dT%H:%M:%SZ')] [ERROR] $*" >&2
}

# Verify staged artifact exists
if [[ ! -f "${STAGING_JAR}" ]]; then
  err "Staged JAR not found at ${STAGING_JAR}"
  exit 1
fi

# Ensure application and backup directories exist with secure permissions
mkdir -p "${APP_DIR}" "${BACKUP_DIR}"
chown "${APP_USER}:${APP_GROUP}" "${APP_DIR}" "${BACKUP_DIR}"
chmod 750 "${APP_DIR}" "${BACKUP_DIR}"

# Back up existing JAR if present for rollback safety
if [[ -f "${TARGET_JAR}" ]]; then
  log "Backing up existing ${TARGET_JAR} to ${BACKUP_JAR}..."
  cp -p "${TARGET_JAR}" "${BACKUP_JAR}"
  chown "${APP_USER}:${APP_GROUP}" "${BACKUP_JAR}"
  chmod 750 "${BACKUP_JAR}"
else
  log "No existing JAR at ${TARGET_JAR}; skipping backup."
fi

# Install new JAR atomically via move
log "Installing new JAR to ${TARGET_JAR}..."
mv -f "${STAGING_JAR}" "${TARGET_JAR}"

# Set ownership and secure permissions (owner rwx, group rx, others none)
chown "${APP_USER}:${APP_GROUP}" "${TARGET_JAR}"
chmod 750 "${TARGET_JAR}"

# Clean up staging directory
rm -rf "${APP_DIR}/staging"

log "Application JAR installed successfully."
