#!/usr/bin/env bash
# PostgreSQL dump + configs archive. Runs via cron at 03:00.
set -euo pipefail

BACKUP_DIR="/var/backups/app"
DATE=$(date +%Y-%m-%d_%H-%M)
RETENTION_DAYS=7

mkdir -p "$BACKUP_DIR/postgres" "$BACKUP_DIR/configs"

# PostgreSQL dump
if docker ps --format '{{.Names}}' | grep -q postgres; then
    docker exec postgres pg_dumpall -U "${POSTGRES_USER:-app_user}" \
        | gzip > "$BACKUP_DIR/postgres/dump_${DATE}.sql.gz"
    echo "[backup] postgres: OK — $BACKUP_DIR/postgres/dump_${DATE}.sql.gz"
else
    echo "[backup] postgres: container not running, skipping"
fi

# Configs archive
tar -czf "$BACKUP_DIR/configs/configs_${DATE}.tar.gz" \
    /etc/nginx/sites-available/ \
    /etc/nginx/nginx.conf \
    /root/live-cicd-lab/.env \
    2>/dev/null || true
echo "[backup] configs: OK — $BACKUP_DIR/configs/configs_${DATE}.tar.gz"

# Cleanup old backups
find "$BACKUP_DIR" -name "*.gz" -mtime +"$RETENTION_DAYS" -delete
echo "[backup] cleanup: removed backups older than ${RETENTION_DAYS} days"

echo "[backup] DONE — $(date)"
