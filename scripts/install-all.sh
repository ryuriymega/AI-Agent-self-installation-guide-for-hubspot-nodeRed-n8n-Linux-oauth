#!/usr/bin/env bash

set -euo pipefail

ENV_FILE="${1:-install.env}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

sudo bash "$SCRIPT_DIR/00-check-host.sh" "$ENV_FILE"
sudo bash "$SCRIPT_DIR/10-install-prereqs.sh" "$ENV_FILE"
bash "$SCRIPT_DIR/20-render-instance.sh" "$ENV_FILE"
bash "$SCRIPT_DIR/30-deploy-hubspot-project.sh" "$ENV_FILE"

cat <<'EOF'

HubSpot upload is complete. Add HUBSPOT_CLIENT_ID and HUBSPOT_CLIENT_SECRET to install.env,
then run:

  sudo bash scripts/40-install-node-red-flow.sh install.env
  bash scripts/50-verify.sh install.env

EOF
