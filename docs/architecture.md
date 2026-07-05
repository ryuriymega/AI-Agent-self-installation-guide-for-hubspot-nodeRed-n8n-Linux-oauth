# Architecture

```text
HubSpot App
  OAuth install/refresh
  Webhook subscriptions
        |
        v
Public HTTPS URL
  https://domain:external-port
        |
        v
Node-RED systemd service
  /hubspot/oauth/callback
  /hubspot/oauth/status
  /hubspot/oauth/auth-url
  /hubspot/oauth/refresh
  /hubspot/webhook
        |
        v
Exec helper scripts
  hubspot_oauth_token.js
  hubspot_webhook_handler.js
        |
        v
Local root-readable files
  hubspot-oauth-token.json
  hubspot-webhooks.jsonl
```

## HubSpot Side

The project template creates a private OAuth app with:

- OAuth auth type.
- Redirect URL set to `PUBLIC_BASE_URL/hubspot/oauth/callback`.
- Webhook target URL set to `PUBLIC_BASE_URL/hubspot/webhook`.
- Contact read/write scopes.
- Optional app card and settings placeholders.

## Node-RED Side

The Node-RED flow exposes HTTP endpoints and uses exec nodes to run helper scripts.

The helper scripts are plain Node.js and require no npm dependencies. They use built-in `fetch`, `fs`, and `path`.

## Token Lifecycle

1. The user opens the HubSpot OAuth authorization URL.
2. HubSpot redirects to Node-RED with a short-lived authorization code.
3. Node-RED runs `hubspot_oauth_token.js exchange`.
4. The helper exchanges the code for access and refresh tokens.
5. The helper stores tokens in a `0600` JSON file.
6. A scheduled Node-RED inject node runs `auto-refresh`.
7. The helper refreshes only when the access token is near expiry.

## Webhook Lifecycle

1. HubSpot sends a webhook batch to `/hubspot/webhook`.
2. Node-RED immediately returns HTTP `204`.
3. Node-RED runs `hubspot_webhook_handler.js`.
4. The helper appends events as JSON Lines for downstream processing.

For production, add HubSpot webhook signature validation before accepting events.
