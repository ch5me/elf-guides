#!/usr/bin/env bash
# Copy a finished run's traces into the local trace folder Elf Studio replays from.
# usage: import-traces.sh <run id>   (needs gh; repo defaults to ch5me/elf-guides)
set -euo pipefail
run="${1:?run id}"
root="${CH5_HANDS_TRACE_DIR:-${XDG_STATE_HOME:-$HOME/.local/state}/ch5/hands-traces}"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
gh run download "$run" -R "${GUIDE_RUNS_REPO:-ch5me/elf-guides}" -D "$tmp"
mkdir -p "$root"
for t in "$tmp"/*/trace/*/; do
  t="${t%/}" # a trailing slash makes cp copy the contents, not the folder
  [ -f "$t/meta.json" ] && rm -rf "$root/$(basename "$t")" && cp -R "$t" "$root/" && echo "imported $(basename "$t")"
done
