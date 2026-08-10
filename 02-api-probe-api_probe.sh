#!/usr/bin/env bash
#
# probe_medusa_api.sh — Probe core Medusa API endpoints and report HTTP status codes.
#
# Usage:
#   ./probe_medusa_api.sh [base_url]
#
# Examples:
#   ./probe_medusa_api.sh
#   ./probe_medusa_api.sh http://localhost:9000
#   ./probe_medusa_api.sh https://api.mystore.com
#
# Optional environment variables:
#   MEDUSA_PUBLISHABLE_KEY  Sent as 'x-publishable-api-key' header on /store/* requests
#                           (required by Medusa v2 store endpoints)
#   MEDUSA_ADMIN_TOKEN      Sent as 'Authorization: Bearer <token>' header on /admin/* requests
#   TIMEOUT                 Per-request timeout in seconds (default: 10)
#
# Exit code:
#   0  all endpoints reachable and none returned a 5xx / connection error
#   1  at least one endpoint returned a connection error or 5xx
#
# Note: num_redirects will always read 0 unless -L (follow redirects) is
# added to the curl call below — curl doesn't chase redirects by default,
# so a 3xx is reported as-is and REDIRECT-classified rather than followed.

set -uo pipefail

BASE_URL="${1:-http://localhost:9000}"
BASE_URL="${BASE_URL%/}"          # strip trailing slash, if any
TIMEOUT="${TIMEOUT:-10}"

# Added my own default publishable key for testing purposes.
MEDUSA_PUBLISHABLE_KEY="${MEDUSA_PUBLISHABLE_KEY:-pk_5a97279fb360ac8dbbf056cda55d5e6081ee05ce4ce017909cb57602fe703bd2}"

ENDPOINTS=(
  "/health"
  "/store/products"
  "/store/carts"
  "/store/customers"
  "/store/orders"
  "/admin/products"
)

STATUSES=()
TIMES=()
CONNECT_TIMES=()
CONTENT_TYPES=()
REDIRECTS=()
RESULTS=()

# Map an HTTP status code (or "000" for connection failure) to a short label.
classify() {
  local code="$1"
  case "$code" in
    000) echo "CONN_ERR" ;;
    2??) echo "OK" ;;
    3??) echo "REDIRECT" ;;
    401|403) echo "AUTH_REQUIRED" ;;
    404) echo "NOT_FOUND" ;;
    4??) echo "CLIENT_ERR" ;;
    5??) echo "SERVER_ERR" ;;
    *)   echo "UNKNOWN" ;;
  esac
}

echo "Probing Medusa API at: ${BASE_URL}"
echo

for endpoint in "${ENDPOINTS[@]}"; do
  url="${BASE_URL}${endpoint}"

  # Attach auth headers where relevant, if provided via env vars.
  header_args=()
  if [[ "$endpoint" == /store/* && -n "${MEDUSA_PUBLISHABLE_KEY:-}" ]]; then
    header_args+=(-H "x-publishable-api-key: ${MEDUSA_PUBLISHABLE_KEY}")
  fi
  if [[ "$endpoint" == /admin/* && -n "${MEDUSA_ADMIN_TOKEN:-}" ]]; then
    header_args+=(-H "Authorization: Bearer ${MEDUSA_ADMIN_TOKEN}")
  fi

  # -s: silent, -o /dev/null: discard body, -w: print status + timing.
  # curl reports http_code=000 when it can't connect at all, so no separate
  # error path is needed for that case.
  raw=$(curl -s -o /dev/null \
        -w "%{http_code}|%{time_total}|%{time_connect}|%{content_type}|%{num_redirects}" \
        --max-time "$TIMEOUT" \
        "${header_args[@]}" \
        "$url" 2>/dev/null)

  [[ -z "$raw" ]] && raw="000|-|-|-|-"

  IFS='|' read -r code time_taken connect_time content_type redirects <<< "$raw"
  content_type="${content_type:--}"   # curl omits this if the server sent no header

  STATUSES+=("$code")
  TIMES+=("$time_taken")
  CONNECT_TIMES+=("$connect_time")
  CONTENT_TYPES+=("$content_type")
#   REDIRECTS+=("$redirects")
  RESULTS+=("$(classify "$code")")
done

# ---- Summary table ----
HDR_FMT="%-20s %-8s %-14s %-9s %-11s %-30s %-10s\n"
printf "$HDR_FMT" "ENDPOINT" "STATUS" "RESULT" "TIME(s)" "CONNECT(s)" "CONTENT-TYPE"
printf "$HDR_FMT" "--------------------" "--------" "--------------" "--------" "----------" "------------------------------" 
for i in "${!ENDPOINTS[@]}"; do
  printf "$HDR_FMT" \
    "${ENDPOINTS[$i]}" "${STATUSES[$i]}" "${RESULTS[$i]}" "${TIMES[$i]}" \
    "${CONNECT_TIMES[$i]}" "${CONTENT_TYPES[$i]}"
done
echo

# Non-zero exit if anything looks broken, so this can be used in CI/health checks.
fail=0
for r in "${RESULTS[@]}"; do
  if [[ "$r" == "CONN_ERR" || "$r" == "SERVER_ERR" ]]; then
    fail=1
  fi
done

exit "$fail"