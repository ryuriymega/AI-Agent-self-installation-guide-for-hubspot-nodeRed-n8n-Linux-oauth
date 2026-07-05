# Agent Runbook

This runbook is for AI agents reproducing the integration on a new Linux instance.

## Inputs Required

- Public HTTPS base URL for Node-RED, including the external port if the port is nonstandard.
- HubSpot account with CLI access.
- HubSpot personal access key for `hs account auth` if the CLI is not already authenticated.
- HubSpot OAuth app client secret after the project is uploaded.
- Node-RED service name and user directory.
- Confirmation that replacing or backing up the target `flows.json` is acceptable.

## Order of Operations

1. Clone the repo.
2. Copy `install.env.example` to `install.env`.
3. Fill public domain/port and local service paths.
4. Run `scripts/00-check-host.sh`.
5. Run `scripts/10-install-prereqs.sh`.
6. Authenticate the HubSpot CLI with `hs account auth` if needed.
7. Run `scripts/20-render-instance.sh`.
8. Run `scripts/30-deploy-hubspot-project.sh`.
9. Copy the HubSpot app client ID and client secret into `install.env`.
10. Run `scripts/40-install-node-red-flow.sh`.
11. Open the auth URL from `/hubspot/oauth/auth-url`.
12. Verify `/hubspot/oauth/status` shows `configured:true`.
13. Run `scripts/50-verify.sh`.

## Systemd Policy

Node-RED must be managed by systemd:

```bash
systemctl status nodered --no-pager
systemctl restart nodered
journalctl -u nodered --no-pager -n 100
```

Do not run `node-red` manually on the same host. That creates a second runtime with different environment, ports, and flow state.

## Secret Policy

Never commit or paste:

- HubSpot personal access keys
- OAuth client secrets
- OAuth access tokens
- OAuth refresh tokens
- Node-RED admin hashes/passwords
- GitHub tokens

Run this before committing:

```bash
scripts/check-secrets.sh
```

## Verification Targets

Public checks:

```bash
curl -ksS "$PUBLIC_BASE_URL/hubspot/health"
curl -ksS "$PUBLIC_BASE_URL/hubspot/oauth/status"
curl -ksS "$PUBLIC_BASE_URL/hubspot/oauth/auth-url"
curl -ksS -X POST "$PUBLIC_BASE_URL/hubspot/oauth/refresh"
curl -ksS -o /tmp/hubspot-webhook.out -w '%{http_code}\n' \
  -X POST "$PUBLIC_BASE_URL/hubspot/webhook" \
  -H 'content-type: application/json' \
  --data '[{"eventId":1,"subscriptionType":"test.event","occurredAt":0}]'
```

Expected:

- Health returns JSON with `ok:true`.
- Status returns `clientIdConfigured:true` and `clientSecretConfigured:true` after secrets are configured.
- Status returns `configured:true` only after OAuth authorization is complete.
- Webhook returns `204`.
- Refresh succeeds after a refresh token is stored.
