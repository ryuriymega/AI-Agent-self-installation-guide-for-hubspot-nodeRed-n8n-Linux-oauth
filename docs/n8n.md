# n8n Notes

n8n is not required for the HubSpot OAuth and webhook path in this repo. Some target hosts may also run n8n, so this repo includes a minimal systemd/env template for consistent service management.

Recommended pattern:

- Keep n8n under systemd.
- Store n8n env in a root-readable env file.
- Put the public URL in `WEBHOOK_URL`.
- Do not run `n8n` manually if a service exists.

Useful checks:

```bash
systemctl status n8n --no-pager
journalctl -u n8n --no-pager -n 100
```

The optional template is in `templates/n8n/systemd/n8n.env.tmpl`.
