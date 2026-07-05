#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
# shellcheck source=lib.sh
. "$SCRIPT_DIR/lib.sh"

ENV_FILE="${1:-install.env}"
load_env "$ENV_FILE"
require_root
require_cmd systemctl
require_env NODE_RED_SERVICE NODE_RED_USER_DIR NODE_RED_FLOW_FILE NODE_RED_HELPER_DIR PUBLIC_BASE_URL HUBSPOT_TOKEN_FILE HUBSPOT_WEBHOOK_LOG

RENDERED_NODE_RED="$ROOT_DIR/rendered/node-red"
if [[ ! -d "$RENDERED_NODE_RED" ]]; then
  echo "Rendered Node-RED assets not found. Run scripts/20-render-instance.sh first." >&2
  exit 2
fi

install -d -m 700 "$NODE_RED_HELPER_DIR"
install -m 700 "$RENDERED_NODE_RED/helpers/hubspot_oauth_token.js" "$NODE_RED_HELPER_DIR/hubspot_oauth_token.js"
install -m 700 "$RENDERED_NODE_RED/helpers/hubspot_webhook_handler.js" "$NODE_RED_HELPER_DIR/hubspot_webhook_handler.js"

install -d -m 700 "$NODE_RED_USER_DIR"
install -m 600 "$RENDERED_NODE_RED/environment" "$NODE_RED_USER_DIR/hubspot-node-red.env"

if [[ "${INSTALL_NODE_RED_SYSTEMD_DROPIN:-true}" == "true" ]]; then
  install -d -m 755 "/etc/systemd/system/${NODE_RED_SERVICE}.service.d"
  install -m 644 "$RENDERED_NODE_RED/systemd/10-hubspot-node-red.conf" "/etc/systemd/system/${NODE_RED_SERVICE}.service.d/10-hubspot-node-red.conf"
  systemctl daemon-reload
fi

if [[ -f "$NODE_RED_FLOW_FILE" && "${BACKUP_EXISTING_NODE_RED:-true}" == "true" ]]; then
  cp "$NODE_RED_FLOW_FILE" "$NODE_RED_FLOW_FILE.$(timestamp).bak"
fi

install -m 600 "$RENDERED_NODE_RED/flows.json" "$NODE_RED_FLOW_FILE"

systemctl restart "$NODE_RED_SERVICE"
sleep 3
systemctl is-active "$NODE_RED_SERVICE"

echo "Node-RED installed. Safe status endpoint:"
curl -ksS "${NODE_RED_PUBLIC_BASE_URL:-$PUBLIC_BASE_URL}/hubspot/oauth/status" || true
echo
