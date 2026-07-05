#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
. "$SCRIPT_DIR/lib.sh"

ENV_FILE="${1:-install.env}"
load_env "$ENV_FILE"
require_cmd hs
require_env HUBSPOT_PROJECT_WORKDIR HUBSPOT_PROJECT_NAME

cd "$HUBSPOT_PROJECT_WORKDIR"

echo "HubSpot account state"
hs account list

echo "Validating project"
hs project validate

echo "Installing UI extension dependencies"
hs project install-deps

echo "Uploading project"
hs project upload

echo "Project info"
hs project info --json

cat <<'EOF'

Next:
1. Open the project URL from the JSON above.
2. Open the app component Auth tab.
3. Copy the OAuth client ID and client secret into install.env.
4. Re-run scripts/40-install-node-red-flow.sh.
EOF
