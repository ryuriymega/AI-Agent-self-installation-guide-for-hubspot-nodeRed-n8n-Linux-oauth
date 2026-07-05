#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if git ls-files --error-unmatch install.env >/dev/null 2>&1; then
  echo "install.env is tracked. Remove it before committing." >&2
  exit 1
fi

patterns=(
  'github_pat_[A-Za-z0-9_]+'
  'pat-[A-Za-z0-9_-]{20,}'
  'HUBSPOT_CLIENT_SECRET=[A-Za-z0-9_-]{8,}'
  'refresh_token[" ]*[:=]["'\''][A-Za-z0-9._-]{20,}'
  'access_token[" ]*[:=]["'\''][A-Za-z0-9._-]{20,}'
)

failed=0
for pattern in "${patterns[@]}"; do
  if git grep -nE "$pattern" -- . ':!scripts/check-secrets.sh'; then
    failed=1
  fi
done

if [[ "$failed" -ne 0 ]]; then
  echo "Potential secret found. Review before committing." >&2
  exit 1
fi

echo "No obvious committed secrets found."
