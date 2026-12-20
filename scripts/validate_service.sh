#!/usr/bin/env bash
# Purpose: Validate the Spring Boot application readiness endpoint (/actuator/health/readiness).
#          If validation fails, roll back to the previous JAR backup and restart the service.

set -euo pipefail

APP_DIR="/opt/production-app"
TARGET_JAR="${APP_DIR}/application.jar"
BACKUP_JAR="${APP_DIR}/backup/application.jar.bak"
SERVICE_NAME="production-app.service"
HEALTH_URL="http://localhost:8080/actuator/health/readiness"
MAX_RETRIES=30
SLEEP_SECONDS=3

log() {
  echo "[$(date -u '+%Y-%m-%dT%H:%M:%SZ')] [INFO] $*"
}

err() {
  echo "[$(date -u '+%Y-%m-%dT%H:%M:%SZ')] [ERROR] $*" >&2
}

rollback() {
  err "Health validation failed. Initiating rollback..."
  if [[ -f "${BACKUP_JAR}" ]]; then
    log "Restoring previous JAR from ${BACKUP_JAR} to ${TARGET_JAR}..."
    cp -p "${BACKUP_JAR}" "${TARGET_JAR}"
    chown appuser:appuser "${TARGET_JAR}"
    chmod 750 "${TARGET_JAR}"
    log "Restarting ${SERVICE_NAME} with previous JAR..."
    systemctl restart "${SERVICE_NAME}" || true
    log "Rollback completed."
  else
    err "No backup JAR found at ${BACKUP_JAR}; cannot roll back automatically."
  fi
}

log "Validating service readiness at ${HEALTH_URL} (max $((MAX_RETRIES * SLEEP_SECONDS))s)..."

for ((attempt = 1; attempt <= MAX_RETRIES; attempt++)); do
  # Check if service is still running
  if ! systemctl is-active --quiet "${SERVICE_NAME}"; then
    err "${SERVICE_NAME} is not active during health check (attempt ${attempt}/${MAX_RETRIES})."
    rollback
    exit 1
  fi

  HTTP_RESPONSE="$(curl -sS -w "\n%{http_code}" "${HEALTH_URL}" 2>/dev/null || true)"
  HTTP_CODE="$(echo "${HTTP_RESPONSE}" | tail -n1)"
  BODY="$(echo "${HTTP_RESPONSE}" | sed '$d')"

  if [[ "${HTTP_CODE}" == "200" ]] && echo "${BODY}" | grep -q '"status"[[:space:]]*:[[:space:]]*"UP"'; then
    log "Service readiness check passed on attempt ${attempt}/${MAX_RETRIES} (HTTP ${HTTP_CODE})."
    exit 0
  fi

  log "Attempt ${attempt}/${MAX_RETRIES}: HTTP ${HTTP_CODE:-000}. Waiting ${SLEEP_SECONDS}s..."
  sleep "${SLEEP_SECONDS}"
done

err "Service failed to become ready after ${MAX_RETRIES} attempts."
rollback
exit 1
