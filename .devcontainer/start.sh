#!/usr/bin/env bash
# Starts the whole stack inside a GitHub Codespace and prints the public link of the app.
set -euo pipefail
cd "$(dirname "$0")/.."

[ -f .env ] || cp .env.example .env
# Optional Codespaces secret: OPENAI_API_KEY (without it the agent runs in rule-based mode).
if [ -n "${OPENAI_API_KEY:-}" ]; then
  sed -i "s|^OPENAI_API_KEY=.*|OPENAI_API_KEY=${OPENAI_API_KEY}|" .env
fi

docker compose up -d --build

# First start only: download SIAT data, build features, train forecasts, evaluate.
if [ ! -f data/raw/.demo_done ]; then
  docker compose run --rm worker python manage.py demo && mkdir -p data/raw && touch data/raw/.demo_done
fi

if [ -n "${CODESPACE_NAME:-}" ]; then
  gh codespace ports visibility 8080:public -c "$CODESPACE_NAME" || echo "Set port 8080 to Public in the Ports tab."
  echo "App: https://${CODESPACE_NAME}-8080.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN:-app.github.dev}"
else
  echo "App: http://localhost:8080"
fi
