#!/usr/bin/env bash
# Pull one or more models into Ollama.
#   scripts/pull-models.sh                 -> pulls the default starter set
#   scripts/pull-models.sh qwen3:8b        -> pulls the named model(s)
# Works with the bundled container, or with a host install when OLLAMA_HOST_MODE=1.
set -euo pipefail

models=("$@")
if [[ ${#models[@]} -eq 0 ]]; then
  # Small, widely used starter models. Browse https://ollama.com/library for current options.
  models=("llama3.2:3b" "nomic-embed-text")
fi

for m in "${models[@]}"; do
  echo ">> pulling $m"
  if [[ "${OLLAMA_HOST_MODE:-0}" == "1" ]]; then
    ollama pull "$m"
  else
    docker compose exec ollama ollama pull "$m"
  fi
done

echo ">> installed models:"
if [[ "${OLLAMA_HOST_MODE:-0}" == "1" ]]; then ollama list; else docker compose exec ollama ollama list; fi
