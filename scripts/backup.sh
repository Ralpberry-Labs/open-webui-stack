#!/usr/bin/env bash
# Back up chat data (Open WebUI volume) and, optionally, models (Ollama volume).
#   scripts/backup.sh              -> backups/open-webui-<date>.tar.gz
#   INCLUDE_MODELS=1 scripts/backup.sh  -> also backs up models (can be many GB)
# The stack is stopped briefly so the SQLite database is consistent.
set -euo pipefail
cd "$(dirname "$0")/.."

project="$(docker compose config --format json 2>/dev/null | python3 -c 'import json,sys; print(json.load(sys.stdin)["name"])' 2>/dev/null || echo ai-stack)"
stamp="$(date +%Y%m%d-%H%M%S)"
mkdir -p backups

docker compose stop open-webui
trap 'docker compose start open-webui >/dev/null' EXIT

backup_volume() {
  local vol="$1" out="$2"
  docker run --rm -v "${project}_${vol}:/data:ro" -v "$PWD/backups:/backup" alpine \
    tar czf "/backup/${out}" -C /data .
  echo "wrote backups/${out}"
}

backup_volume open-webui "open-webui-${stamp}.tar.gz"
if [[ "${INCLUDE_MODELS:-0}" == "1" ]]; then
  backup_volume ollama "ollama-${stamp}.tar.gz"
fi
