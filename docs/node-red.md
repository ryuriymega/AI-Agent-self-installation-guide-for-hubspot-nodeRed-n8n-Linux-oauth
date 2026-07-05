# Node-RED Notes

The installer writes:

- Helper scripts to `NODE_RED_HELPER_DIR`.
- Environment file to `NODE_RED_USER_DIR/hubspot-node-red.env`.
- Optional systemd drop-in to load that env file.
- Flow JSON to `NODE_RED_FLOW_FILE`, backing up the previous file if configured.

The flow uses HTTP input nodes and exec nodes.

## Safe Commands

```bash
systemctl status "$NODE_RED_SERVICE" --no-pager
journalctl -u "$NODE_RED_SERVICE" --no-pager -n 100
systemctl restart "$NODE_RED_SERVICE"
```

## Endpoints

- `GET /hubspot/health`
- `GET /hubspot/oauth/status`
- `GET /hubspot/oauth/auth-url`
- `GET /hubspot/oauth/callback`
- `POST /hubspot/oauth/refresh`
- `POST /hubspot/webhook`

## Token File

The helper writes OAuth tokens to `HUBSPOT_TOKEN_FILE` with mode `0600`.

Do not expose the `access` helper command over HTTP. It prints an access token for local scripts.
