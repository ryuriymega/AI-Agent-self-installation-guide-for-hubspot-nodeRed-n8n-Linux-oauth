#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
. "$SCRIPT_DIR/lib.sh"

ENV_FILE="${1:-install.env}"
load_env "$ENV_FILE"
require_cmd curl
require_env PUBLIC_BASE_URL

echo "Health"
curl -ksS "$PUBLIC_BASE_URL/hubspot/health"
echo

echo "OAuth status"
curl -ksS "$PUBLIC_BASE_URL/hubspot/oauth/status"
echo

echo "OAuth auth URL"
curl -ksS "$PUBLIC_BASE_URL/hubspot/oauth/auth-url"
echo

echo "Webhook test"
status_code="$(
  curl -ksS -o /tmp/hubspot-node-red-webhook-test.out -w '%{http_code}' \
    -X POST "$PUBLIC_BASE_URL/hubspot/webhook" \
    -H 'content-type: application/json' \
    --data '[{"eventId":1,"subscriptionType":"test.verify","occurredAt":0}]'
)"
echo "webhook_status=$status_code"

echo "Refresh test"
curl -ksS -X POST "$PUBLIC_BASE_URL/hubspot/oauth/refresh" || true
echo
