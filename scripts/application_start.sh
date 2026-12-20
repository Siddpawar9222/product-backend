#!/usr/bin/env bash
set -euo pipefail

AWS_REGION="ap-south-1"
ENV_FILE="/opt/production-app/.env"

log() {
  echo "[$(date -u '+%Y-%m-%dT%H:%M:%SZ')] [backend:application_start] $*"
}

# If RDS_SECRET_ARN and RDS_ENDPOINT are provided (for example in /opt/production-app/rds.conf),
# retrieve the RDS-managed password from AWS Secrets Manager at runtime without storing credentials in Git/S3.
if [[ -f /opt/production-app/rds.conf ]]; then
  # shellcheck disable=SC1091
  source /opt/production-app/rds.conf
  if [[ -n "${RDS_SECRET_ARN:-}" && -n "${RDS_ENDPOINT:-}" ]]; then
    log "Fetching database credentials from AWS Secrets Manager..."
    SECRET_JSON="$(aws secretsmanager get-secret-value \
      --region "${AWS_REGION}" \
      --secret-id "${RDS_SECRET_ARN}" \
      --query 'SecretString' \
      --output text)"
    DB_USER="$(echo "${SECRET_JSON}" | jq -r '.username')"
    DB_PASS="$(echo "${SECRET_JSON}" | jq -r '.password')"
    DB_NAME="${RDS_DB_NAME:-productiondb}"

    umask 077
    cat > "${ENV_FILE}" <<EOF
SPRING_DATASOURCE_URL=jdbc:postgresql://${RDS_ENDPOINT}/${DB_NAME}
SPRING_DATASOURCE_USERNAME=${DB_USER}
SPRING_DATASOURCE_PASSWORD=${DB_PASS}
EOF
    chown appuser:appuser "${ENV_FILE}"
    chmod 600 "${ENV_FILE}"
    log "Runtime environment file refreshed securely."
  fi
fi

log "Starting production-app.service..."
systemctl start production-app.service
log "Start command issued."
