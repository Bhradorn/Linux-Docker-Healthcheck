set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LOG_DIR="${PROJECT_DIR}/logs"
LOG_FILE="${LOG_DIR}/healthcheck.log"
ENV_FILE="${PROJECT_DIR}/.env"

mkdir -p "$LOG_DIR"

if [ -f "$ENV_FILE" ]; then
  set -a
  source "$ENV_FILE"
  set +a
fi

URL="${HEALTH_URL:-http://localhost:8080/health}"
WEBHOOK_URL="${DISCORD_WEBHOOK_URL:-}"
TIMESTAMP="$(date '+%Y-%m-%d %H:%M:%S %z')"

RESPONSE="$(curl -sS -m 5 -w "\n%{http_code}" "$URL" 2>/dev/null || printf "\n000")"
HTTP_CODE="$(echo "$RESPONSE" | tail -n1)"
BODY="$(echo "$RESPONSE" | sed '$d' | tr -d '\r\n')"
[ -z "$BODY" ] && BODY="<empty>"

send_discord_alert() {
  local message="$1"
  if [ -n "$WEBHOOK_URL" ] && [[ "$WEBHOOK_URL" != *"YOUR_ID"* ]]; then
    curl -sS -H "Content-Type: application/json" \
      -X POST \
      -d "{\"content\": \"$message\"}" \
      "$WEBHOOK_URL" >/dev/null 2>&1 || true
  fi
}

if [ "$HTTP_CODE" -eq 200 ] && [ "$BODY" = "healthy" ]; then
  echo "$TIMESTAMP | OK | status=$HTTP_CODE | body=$BODY | url=$URL" | tee -a "$LOG_FILE"
  exit 0
else
  echo "$TIMESTAMP | FAIL | status=$HTTP_CODE | body=$BODY | url=$URL" | tee -a "$LOG_FILE"
  send_discord_alert "🚨 **[ALERT] Service DOWN**\n• URL: \`$URL\`\n• Status: \`$HTTP_CODE\`\n• Body: \`$BODY\`\n• Time: \`$TIMESTAMP\`"
  exit 1
fi
