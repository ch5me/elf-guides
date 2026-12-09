#!/usr/bin/env bash
# Pre-grant macOS privacy (TCC) permissions to an app on a disposable CI runner.
# GitHub-hosted macOS runners ship with SIP off and writable TCC databases, so this
# replaces clicking "Allow" on permission prompts. Never run this on a real Mac.
# Usage: scripts/grant-tcc.sh <bundle-id> [service ...]
set -euo pipefail

if [ "${GITHUB_ACTIONS:-}" != "true" ] && [ "${ELF_GUIDE_SANDBOX_VM:-}" != "1" ]; then
  echo "grant-tcc: refusing outside a disposable CI runner or sandbox VM" >&2
  exit 1
fi

CLIENT="$1"; shift
SERVICES=("$@")
[ ${#SERVICES[@]} -gt 0 ] || SERVICES=(Microphone Camera ScreenCapture Accessibility ListenEvent PostEvent)

USER_DB="$HOME/Library/Application Support/com.apple.TCC/TCC.db"
SYSTEM_DB="/Library/Application Support/com.apple.TCC/TCC.db"
NOW=$(date +%s)

grant() {
  local db="$1" service="kTCCService$2" sudo_cmd="$3"
  local cols
  cols=$($sudo_cmd sqlite3 "$db" "SELECT count(*) FROM pragma_table_info('access');")
  local values
  case "$cols" in
    17) values="'$service','$CLIENT',0,2,4,1,NULL,NULL,0,'UNUSED',NULL,0,$NOW,NULL,NULL,'UNUSED',$NOW" ;;
    14) values="'$service','$CLIENT',0,2,4,1,NULL,NULL,0,'UNUSED',NULL,0,$NOW,NULL" ;;
    *) echo "grant-tcc: unknown TCC schema ($cols columns) in $db" >&2; return 1 ;;
  esac
  $sudo_cmd sqlite3 "$db" "INSERT OR REPLACE INTO access VALUES($values);"
  echo "granted $service -> $CLIENT ($db)"
}

for s in "${SERVICES[@]}"; do
  case "$s" in
    ScreenCapture|Accessibility|ListenEvent|PostEvent) grant "$SYSTEM_DB" "$s" sudo ;;
    *) grant "$USER_DB" "$s" "" ;;
  esac
done
