#!/usr/bin/env bash
# HTTP probe + SSL expiry + disk usage alert via Telegram.
set -euo pipefail

TELEGRAM_TOKEN="${TELEGRAM_BOT_TOKEN:-}"
TELEGRAM_CHAT="${TELEGRAM_CHAT_ID:-}"
DISK_THRESHOLD=85
SSL_WARN_DAYS=14

send_alert() {
    local msg="$1"
    echo "[alert] $msg"
    if [[ -n "$TELEGRAM_TOKEN" && -n "$TELEGRAM_CHAT" ]]; then
        curl -s -X POST "https://api.telegram.org/bot${TELEGRAM_TOKEN}/sendMessage" \
            -d "chat_id=${TELEGRAM_CHAT}" \
            -d "text=🔴 VPS ALERT: ${msg}" > /dev/null
    fi
}

# HTTP probe
ENDPOINTS=(
    "http://localhost:8000/health"
    "https://agent.swiftstream.ru/cicd/health"
)
for url in "${ENDPOINTS[@]}"; do
    status=$(curl -s -o /dev/null -w "%{http_code}" --max-time 5 "$url" || echo "000")
    if [[ "$status" != "200" ]]; then
        send_alert "HTTP probe failed: $url returned $status"
    else
        echo "[health] $url → $status OK"
    fi
done

# SSL expiry
DOMAINS=("agent.swiftstream.ru")
for domain in "${DOMAINS[@]}"; do
    expiry=$(echo | openssl s_client -servername "$domain" -connect "${domain}:443" 2>/dev/null \
        | openssl x509 -noout -enddate 2>/dev/null | cut -d= -f2 || echo "")
    if [[ -n "$expiry" ]]; then
        days=$(( ($(date -d "$expiry" +%s) - $(date +%s)) / 86400 ))
        if [[ $days -lt $SSL_WARN_DAYS ]]; then
            send_alert "SSL cert for $domain expires in ${days} days"
        else
            echo "[ssl] $domain → ${days} days left"
        fi
    fi
done

# Disk usage
while IFS= read -r line; do
    usage=$(echo "$line" | awk '{print $5}' | tr -d '%')
    mount=$(echo "$line" | awk '{print $6}')
    if [[ "$usage" -gt "$DISK_THRESHOLD" ]]; then
        send_alert "Disk ${mount} is ${usage}% full"
    else
        echo "[disk] $mount → ${usage}%"
    fi
done < <(df -h --output=source,size,used,avail,pcent,target | grep '^/dev' | grep -v 'tmpfs')

echo "[healthcheck] DONE — $(date)"
