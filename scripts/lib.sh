#!/usr/bin/env bash

set -euo pipefail

repo_root() {
  local script_dir
  script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  cd "$script_dir/.." && pwd
}

load_env() {
  local env_file="${1:-install.env}"
  if [[ ! -f "$env_file" ]]; then
    echo "Missing env file: $env_file" >&2
    echo "Copy install.env.example to install.env and edit it first." >&2
    exit 2
  fi
  set -a
  # shellcheck disable=SC1090
  . "$env_file"
  set +a
}

require_cmd() {
  local cmd="$1"
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "Missing required command: $cmd" >&2
    exit 2
  fi
}

require_root() {
  if [[ "${EUID:-$(id -u)}" -ne 0 ]]; then
    echo "Run this script as root, usually with sudo." >&2
    exit 2
  fi
}

require_env() {
  local missing=0
  local name
  for name in "$@"; do
    if [[ -z "${!name:-}" ]]; then
      echo "Missing required env var: $name" >&2
      missing=1
    fi
  done
  if [[ "$missing" -ne 0 ]]; then
    exit 2
  fi
}

redact_env_line() {
  sed -E 's/^(.*(SECRET|TOKEN|KEY|PASSWORD).*=).*/\1[REDACTED]/I'
}

timestamp() {
  date -u +%Y%m%dT%H%M%SZ
}
