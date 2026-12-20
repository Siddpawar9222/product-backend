#!/usr/bin/env bash
set -euo pipefail

log() {
  echo "[$(date -u '+%Y-%m-%dT%H:%M:%SZ')] [backend:before_install] $*"
}

log "Validating required directories and application user..."
id -u appuser >/dev/null 2>&1 || { echo "ERROR: appuser does not exist."; exit 1; }

mkdir -p /opt/production-app /opt/production-app/backup /var/log/production-app
chown -R appuser:appuser /opt/production-app /var/log/production-app
chmod 750 /opt/production-app /opt/production-app/backup /var/log/production-app

log "Cleaning staging directory /tmp/codedeploy-backend..."
rm -rf /tmp/codedeploy-backend
mkdir -p /tmp/codedeploy-backend

log "BeforeInstall completed."
