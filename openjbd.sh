#!/usr/bin/env bash
set -euo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
rfkill unblock bluetooth >/dev/null 2>&1 || true

BIN="$DIR/flutter_app/build/linux/x64/release/bundle/openjbd_app"
REBUILD=0
if [[ "${1:-}" == "--rebuild" ]]; then
  REBUILD=1
  shift
fi

if [[ ! -x "$BIN" || "$REBUILD" -eq 1 ]]; then
  FLUTTER="$(command -v flutter || true)"
  if [[ -z "$FLUTTER" ]]; then
    FLUTTER="$HOME/.local/share/flutter/bin/flutter"
  fi
  (cd "$DIR/flutter_app" && "$FLUTTER" build linux --release)
fi

exec "$BIN" "$@"
