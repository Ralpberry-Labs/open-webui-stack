#!/usr/bin/env bash
# Create .env from .env.example with fresh random secrets. Refuses to overwrite an existing .env.
set -euo pipefail
cd "$(dirname "$0")/.."

if [[ -f .env ]]; then
  echo ".env already exists; not overwriting." >&2
  exit 1
fi

gen() { openssl rand -hex 32; }

sed -e "s/^WEBUI_SECRET_KEY=.*/WEBUI_SECRET_KEY=$(gen)/" \
    -e "s/^SEARXNG_SECRET=.*/SEARXNG_SECRET=$(gen)/" \
    .env.example > .env
chmod 600 .env
echo "Wrote .env with new secrets. Review it, then run: docker compose up -d"
