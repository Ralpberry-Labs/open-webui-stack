#!/usr/bin/env bash
# Static checks that need no running containers and download nothing:
#  1. shell scripts parse
#  2. compose files render with dummy secrets (requires the docker compose CLI)
#  3. SearXNG settings enable the JSON format Open WebUI needs
set -euo pipefail
cd "$(dirname "$0")/.."
status=0

for f in scripts/*.sh tests/*.sh; do
  if bash -n "$f"; then echo "ok    syntax $f"; else echo "FAIL  syntax $f"; status=1; fi
done

if docker compose version >/dev/null 2>&1; then
  export WEBUI_SECRET_KEY=test SEARXNG_SECRET=test
  for combo in "compose.yaml" "compose.yaml compose.gpu.yaml"; do
    args=(); for f in $combo; do args+=(-f "$f"); done
    if docker compose --env-file /dev/null "${args[@]}" --profile https config -q; then
      echo "ok    compose config: $combo"
    else
      echo "FAIL  compose config: $combo"; status=1
    fi
  done
  out="$(docker compose --env-file /dev/null -f compose.yaml config 2>/dev/null)"
  grep -q '127.0.0.1' <<<"$out" && echo "ok    UI bound to localhost" || { echo "FAIL  UI not bound to localhost"; status=1; }
  # The required-variable guard must fire when secrets are missing
  if env -u WEBUI_SECRET_KEY -u SEARXNG_SECRET docker compose --env-file /dev/null -f compose.yaml config -q 2>/dev/null; then
    echo "FAIL  missing secrets were not rejected"; status=1
  else
    echo "ok    missing secrets rejected"
  fi
else
  echo "skip  docker compose not installed"
fi

if grep -Eq '^\s*-\s*json\s*$' searxng/settings.yml; then
  echo "ok    searxng json format enabled"
else
  echo "FAIL  searxng json format missing"; status=1
fi

exit "$status"
