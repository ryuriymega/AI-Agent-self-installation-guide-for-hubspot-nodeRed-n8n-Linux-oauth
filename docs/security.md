# Security Notes

This repo is designed for test/development automation but uses a few production-safe habits:

- Tokens are written with mode `0600`.
- Status endpoints return booleans and timestamps, not token values.
- Client secrets are stored in local env files, not in repo templates.
- Node-RED is restarted through systemd so the same environment is used every time.

Hardening to add before production:

- Validate HubSpot webhook signatures with the app client secret.
- Protect non-HubSpot public HTTP endpoints with middleware, auth, IP allowlists, or a reverse proxy.
- Set a stable Node-RED `credentialSecret` in `settings.js`.
- Avoid replacing shared `flows.json`; merge flows through the Node-RED Admin API or a controlled deployment pipeline.
- Rotate HubSpot OAuth client secrets if they were ever exposed.
