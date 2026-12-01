#!/usr/bin/env bash
# Check that each service answers. Exit code is the number of failed checks.
set -uo pipefail
cd "$(dirname "$0")/.."

port="$(grep -E '^WEBUI_PORT=' .env 2>/dev/null | cut -d= -f2)"
port="${port:-3000}"
fail=0

check() {
  local name="$1"; shift
  if "$@" >/dev/null 2>&1; then echo "ok    $name"; else echo "FAIL  $name"; fail=$((fail + 1)); fi
}

check "open-webui  http://127.0.0.1:${port}/health" \
  curl -fsS --max-time 5 "http://127.0.0.1:${port}/health"
check "ollama      (from open-webui container)" \
  docker compose exec -T open-webui sh -c 'curl -fsS --max-time 5 "$OLLAMA_BASE_URL/api/version"'
check "searxng     json search (from open-webui container)" \
  docker compose exec -T open-webui sh -c 'curl -fsS --max-time 10 "http://searxng:8080/search?q=test&format=json"'

exit "$fail"
