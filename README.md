# AI Agent Self-Installation Guide for HubSpot, Node-RED, n8n, Linux, and OAuth

This repo packages a reusable version of a working HubSpot private OAuth app backed by Node-RED on Linux. It is written for future AI agents that need to reproduce the same shape of integration on a similar host with different public domains, external ports, HubSpot accounts, and service names.

The live pattern this repo captures:

- HubSpot CLI installed with npm.
- HubSpot project on platform `2026.03`.
- Private OAuth app with contact read/write scopes.
- Public Node-RED HTTPS endpoint for OAuth callback and webhooks.
- Node-RED managed only through `systemd`.
- OAuth refresh token stored locally with mode `0600`.
- Scheduled Node-RED exec node refreshes the HubSpot access token.
- Optional n8n notes/templates for hosts that also run n8n.

No production secrets, OAuth tokens, personal access keys, or Node-RED credentials belong in this repo.

## Quick Start

On a target host:

```bash
git clone https://github.com/ryuriymega/AI-Agent-self-installation-guide-for-hubspot-nodeRed-n8n-Linux-oauth.git
cd AI-Agent-self-installation-guide-for-hubspot-nodeRed-n8n-Linux-oauth
cp install.env.example install.env
$EDITOR install.env
```

Then run the steps in order:

```bash
sudo bash scripts/00-check-host.sh install.env
sudo bash scripts/10-install-prereqs.sh install.env
sudo bash scripts/20-render-instance.sh install.env
bash scripts/30-deploy-hubspot-project.sh install.env
sudo bash scripts/40-install-node-red-flow.sh install.env
bash scripts/50-verify.sh install.env
```

After the HubSpot project is uploaded, get the app client ID and client secret from HubSpot:

1. Run `hs project info --json` inside the rendered HubSpot project to get app/project metadata.
2. Open the project in HubSpot.
3. Open the app component, then the Auth tab.
4. Copy the OAuth client ID and client secret into `install.env`.
5. Re-run:

```bash
sudo bash scripts/40-install-node-red-flow.sh install.env
bash scripts/50-verify.sh install.env
```

Finally, open the authorization URL printed by:

```bash
curl -ksS "$PUBLIC_BASE_URL/hubspot/oauth/auth-url"
```

Approving the app redirects to Node-RED, exchanges the auth code, and stores the refresh token.

## Key Public Endpoints

Assuming `PUBLIC_BASE_URL=https://example.your-domain.com:49172`:

- `GET /hubspot/health`
- `GET /hubspot/oauth/status`
- `GET /hubspot/oauth/auth-url`
- `GET /hubspot/oauth/callback`
- `POST /hubspot/oauth/refresh`
- `POST /hubspot/webhook`

## Agent Rules

- Do not commit `install.env`, token files, Node-RED credential files, or HubSpot secrets.
- Do not start Node-RED manually with `node-red`; use `systemctl`.
- Treat HubSpot personal access keys, OAuth client secrets, access tokens, and refresh tokens as secrets.
- Prefer `hs project validate`, `hs project upload`, and `hs project info --json` for HubSpot app state.
- Use the public health/status endpoints and `journalctl -u nodered` for verification.

See [docs/agent-runbook.md](docs/agent-runbook.md) for the full flow.
