# HubSpot Notes

## CLI Auth

Install and authenticate the CLI:

```bash
npm install -g @hubspot/cli
hs account auth
hs doctor
```

Use a HubSpot personal access key for CLI/project operations. That key is separate from the OAuth app refresh token used by Node-RED.

## Project Deploy

The rendered project is uploaded with:

```bash
cd "$HUBSPOT_PROJECT_WORKDIR"
hs project validate
hs project install-deps
hs project upload
hs project info --json
```

The upload creates the private OAuth app and webhook subscriptions. After upload, the app Auth tab exposes the client ID and client secret needed by Node-RED.

## OAuth

The Node-RED callback exchanges HubSpot authorization codes at:

```text
POST https://api.hubapi.com/oauth/2026-03/token
```

The refresh token is stored on the Linux host, not in HubSpot project files.

## Webhooks

The default template subscribes to:

- Contact creation
- Contact `firstname` property change
- Legacy contact `lastname` property change

Edit `templates/hubspot-project/src/app/webhooks/webhooks-hsmeta.json.tmpl` before rendering if a target instance needs different subscriptions.
