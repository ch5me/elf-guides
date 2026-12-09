#!/usr/bin/env bash
# Fetch a pinned app/CLI from the private mirror (vendor URL fallback), verified by sha256.
# See scripts/fetch-app.py for usage.
exec python3 -I "$(dirname "$0")/fetch-app.py" "$@"
