#!/usr/bin/env bash
# Prune Docker images + rotate old logs. Runs weekly via cron.
set -euo pipefail

echo "[cleanup] START — $(date)"

# Docker prune
removed=$(docker system prune -af --filter "until=168h" 2>&1)
echo "[cleanup] docker prune: done"
echo "$removed" | grep -E "Total reclaimed|deleted" | head -5 || true

# Remove dangling volumes (only unattached)
docker volume prune -f 2>/dev/null && echo "[cleanup] volumes: pruned"

# Rotate app logs older than 30 days
LOG_DIR="/var/log/nginx"
if [[ -d "$LOG_DIR" ]]; then
    find "$LOG_DIR" -name "*.log.*.gz" -mtime +30 -delete
    echo "[cleanup] nginx logs: rotated"
fi

# Rotate journal logs
journalctl --vacuum-time=30d --vacuum-size=500M 2>/dev/null || true
echo "[cleanup] journal: vacuumed"

echo "[cleanup] DONE — $(date)"
