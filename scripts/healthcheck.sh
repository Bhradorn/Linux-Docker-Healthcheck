#!/usr/bin/env bash
set -euo pipefail

URL="${1:-http://localhost:8080/health}"
LOG_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/logs"
LOG_FILE="${LOG_DIR}/healthcheck.log"

mkdir -p "${LOG_DIR}"

TIMESTAMP="$(date '+%Y-%m-%d %H:%M:%S %z')"
BODY_FILE="$(mktemp)"
trap 'rm -f "${BODY_FILE}"' EXIT

HTTP_CODE="$(curl -sS -m 5 -o "${BODY_FILE}" -w "%{http_code}" "${URL}" || true)"
HTTP_CODE="${HTTP_CODE:-000}"
BODY="$(tr -d '\r\n' < "${BODY_FILE}")"

if [[ "${HTTP_CODE}" == "200" && "${BODY}" == "healthy" ]]; then
    echo "${TIMESTAMP} | OK | status=${HTTP_CODE} | body=${BODY} | url=${URL}" | tee -a "${LOG_FILE}"
    exit 0
else
    echo "${TIMESTAMP} | FAIL | status=${HTTP_CODE} | body=${BODY:-<empty>} | url=${URL}" | tee -a "${LOG_FILE}"
    exit 1
fi
