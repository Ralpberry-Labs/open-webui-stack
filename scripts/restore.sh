#!/usr/bin/env bash
# Restore an Open WebUI backup made by backup.sh into the open-webui volume.
#   scripts/restore.sh backups/open-webui-20261201-101500.tar.gz
# WARNING: replaces the current contents of the volume.
set -euo pipefail
cd "$(dirname "$0")/.."

archive="${1:?usage: restore.sh <backup.tar.gz>}"
[[ -f "$archive" ]] || { echo "no such file: $archive" >&2; exit 1; }

project="$(docker compose config --format json 2>/dev/null | python3 -c 'import json,sys; print(json.load(sys.stdin)["name"])' 2>/dev/null || echo ai-stack)"
read -r -p "Replace all Open WebUI data with $archive? [y/N] " ok
[[ "$ok" == "y" || "$ok" == "Y" ]] || exit 1

docker compose stop open-webui
docker run --rm -v "${project}_open-webui:/data" -v "$(cd "$(dirname "$archive")" && pwd):/backup:ro" alpine \
  sh -c "rm -rf /data/* /data/..?* /data/.[!.]* 2>/dev/null; tar xzf /backup/$(basename "$archive") -C /data"
docker compose start open-webui
echo "restored $archive"
