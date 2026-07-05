#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
. "$SCRIPT_DIR/lib.sh"

ENV_FILE="${1:-install.env}"
load_env "$ENV_FILE"

echo "Host check"
echo "=========="
echo "Env file: $ENV_FILE"
echo "Public base URL: ${PUBLIC_BASE_URL:-}"
echo "Node-RED service: ${NODE_RED_SERVICE:-nodered}"
echo "Node-RED user dir: ${NODE_RED_USER_DIR:-/root/.node-red}"
echo "HubSpot project workdir: ${HUBSPOT_PROJECT_WORKDIR:-}"
echo

for cmd in node npm git curl systemctl journalctl; do
  if command -v "$cmd" >/dev/null 2>&1; then
    printf '%-12s %s\n' "$cmd" "$(command -v "$cmd")"
  else
    printf '%-12s %s\n' "$cmd" "missing"
  fi
done

if command -v hs >/dev/null 2>&1; then
  echo "hs version: $(hs --version)"
else
  echo "hs version: missing"
fi

if command -v gh >/dev/null 2>&1; then
  gh auth status || true
fi

echo
systemctl status "${NODE_RED_SERVICE:-nodered}" --no-pager --lines=8 || true

if systemctl list-unit-files | grep -q "^${N8N_SERVICE:-n8n}.service"; then
  echo
  systemctl status "${N8N_SERVICE:-n8n}" --no-pager --lines=8 || true
fi
