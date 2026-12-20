#!/usr/bin/env bash
set -euo pipefail

HEALTH_URL="http://127.0.0.1:8080/actuator/health/readiness"
TARGET_JAR="/opt/production-app/application.jar"
BACKUP_JAR="/opt/production-app/backup/application.jar.bak"
MAX_ATTEMPTS=30
SLEEP_SECONDS=3

log() {
  echo "[$(date -u '+%Y-%m-%dT%H:%M:%SZ')] [backend:validate_service] $*"
}

restore_previous_jar() {
  if [[ -f "${BACKUP_JAR}" ]]; then
    log "Health check failed; restoring previous JAR from ${BACKUP_JAR}..."
    systemctl stop production-app.service || true
    install -o appuser -g appuser -m 500 "${BACKUP_JAR}" "${TARGET_JAR}"
    systemctl start production-app.service || true
    log "Previous JAR restored."
  else
    log "No backup JAR found at ${BACKUP_JAR}; cannot restore."
  fi
}

log "Waiting for Spring Boot readiness at ${HEALTH_URL}..."
for ((i = 1; i <= MAX_ATTEMPTS; i++)); do
  if ! systemctl is-active --quiet production-app.service; then
    log "ERROR: production-app.service exited unexpectedly."
    journalctl -u production-app.service -n 50 --no-pager || true
    restore_previous_jar
    exit 1
  fi

  HTTP_CODE="$(curl -s -o /tmp/health-response.json -w '%{http_code}' "${HEALTH_URL}" || echo "000")"
  if [[ "${HTTP_CODE}" == "200" ]] && grep -q '"UP"' /tmp/health-response.json; then
    log "Health check passed (HTTP ${HTTP_CODE}): $(cat /tmp/health-response.json)"
    rm -f /tmp/health-response.json
    exit 0
  fi

  log "Attempt ${i}/${MAX_ATTEMPTS}: HTTP ${HTTP_CODE}, retrying in ${SLEEP_SECONDS}s..."
  sleep "${SLEEP_SECONDS}"
done

log "ERROR: Service failed to pass readiness probe within $((MAX_ATTEMPTS * SLEEP_SECONDS))s."
journalctl -u production-app.service -n 50 --no-pager || true
rm -f /tmp/health-response.json
restore_previous_jar
exit 1
