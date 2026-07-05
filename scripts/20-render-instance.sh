#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
# shellcheck source=lib.sh
. "$SCRIPT_DIR/lib.sh"

ENV_FILE="${1:-install.env}"
load_env "$ENV_FILE"
require_cmd node
require_env PUBLIC_BASE_URL HUBSPOT_PROJECT_WORKDIR HUBSPOT_PROJECT_NAME HUBSPOT_PLATFORM_VERSION NODE_RED_HELPER_DIR NODE_RED_USER_DIR NODE_RED_FLOW_FILE

RENDERED_DIR="$ROOT_DIR/rendered"
mkdir -p "$RENDERED_DIR"

render_tree() {
  local template_root="$1"
  local output_root="$2"
  local source rel target
  while IFS= read -r source; do
    rel="${source#$template_root/}"
    if [[ "$rel" == *.tmpl ]]; then
      target="$output_root/${rel%.tmpl}"
      node "$SCRIPT_DIR/render-template.js" "$source" "$target"
    else
      target="$output_root/$rel"
      mkdir -p "$(dirname "$target")"
      cp "$source" "$target"
    fi
  done < <(find "$template_root" -type f | sort)
}

mkdir -p "$HUBSPOT_PROJECT_WORKDIR"
render_tree "$ROOT_DIR/templates/hubspot-project" "$HUBSPOT_PROJECT_WORKDIR"
render_tree "$ROOT_DIR/templates/node-red" "$RENDERED_DIR/node-red"
render_tree "$ROOT_DIR/templates/n8n" "$RENDERED_DIR/n8n"

chmod +x "$RENDERED_DIR"/node-red/helpers/*.js 2>/dev/null || true

echo "Rendered HubSpot project: $HUBSPOT_PROJECT_WORKDIR"
echo "Rendered Node-RED assets: $RENDERED_DIR/node-red"
echo "Rendered n8n assets: $RENDERED_DIR/n8n"
