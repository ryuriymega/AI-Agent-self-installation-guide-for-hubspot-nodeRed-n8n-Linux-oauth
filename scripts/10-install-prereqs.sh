#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
. "$SCRIPT_DIR/lib.sh"

ENV_FILE="${1:-install.env}"
load_env "$ENV_FILE"
require_root

if command -v apt-get >/dev/null 2>&1; then
  apt-get update
  apt-get install -y ca-certificates curl git jq
else
  echo "apt-get not found. Install ca-certificates, curl, git, jq, Node.js, and npm with the host package manager." >&2
fi

if ! command -v node >/dev/null 2>&1 || ! command -v npm >/dev/null 2>&1; then
  if command -v apt-get >/dev/null 2>&1; then
    apt-get install -y nodejs npm
  else
    echo "Node.js/npm missing and no apt-get available." >&2
    exit 2
  fi
fi

if ! command -v hs >/dev/null 2>&1; then
  npm install -g @hubspot/cli
fi

if [[ "${INSTALL_NODE_RED_IF_MISSING:-false}" == "true" ]] && ! command -v node-red >/dev/null 2>&1; then
  npm install -g --unsafe-perm node-red
fi

echo "Versions"
echo "========"
node --version
npm --version
hs --version

if systemctl list-unit-files | grep -q "^${NODE_RED_SERVICE:-nodered}.service"; then
  systemctl is-enabled "${NODE_RED_SERVICE:-nodered}" || true
else
  echo "Node-RED systemd service ${NODE_RED_SERVICE:-nodered}.service was not found." >&2
  echo "Install or create the service before running 40-install-node-red-flow.sh." >&2
fi
