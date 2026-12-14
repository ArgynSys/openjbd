#!/usr/bin/env bash
set -euo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
rfkill unblock bluetooth >/dev/null 2>&1 || true
exec "$DIR/.venv/bin/python" "$DIR/desktop/app.py" "$@"
