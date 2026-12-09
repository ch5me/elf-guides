#!/usr/bin/env bash
# Pre-grant macOS privacy (TCC) permissions to an app on a disposable CI runner.
# GitHub-hosted macOS runners ship with SIP off and writable TCC databases, so this
# replaces clicking "Allow" on permission prompts. Never run this on a real Mac.
# Usage: scripts/grant-tcc.sh <bundle-id> [service ...]   (service: Microphone, ScreenCapture, ...,
#        or AppleEvents=<target bundle id> to let the app control another app)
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

sql() { # tccd keeps the database open; wait for its lock instead of failing.
  local sudo_cmd="$1" db="$2" query="$3" i
  for i in 1 2 3 4 5; do
    $sudo_cmd sqlite3 -cmd ".timeout 10000" "$db" "$query" && return 0
    sleep 2
  done
  return 1
}

grant() {
  # $2 is a service name, or AppleEvents=<target bundle id> to allow controlling that app.
  local db="$1" service="kTCCService${2%%=*}" sudo_cmd="$3" target="UNUSED"
  [[ "$2" == *=* ]] && target="${2#*=}"
  local cols
  cols=$(sql "$sudo_cmd" "$db" "SELECT count(*) FROM pragma_table_info('access');")
  local values
  case "$cols" in
    17) values="'$service','$CLIENT',0,2,4,1,NULL,NULL,0,'$target',NULL,0,$NOW,NULL,NULL,'UNUSED',$NOW" ;;
    14) values="'$service','$CLIENT',0,2,4,1,NULL,NULL,0,'$target',NULL,0,$NOW,NULL" ;;
    *) echo "grant-tcc: unknown TCC schema ($cols columns) in $db" >&2; return 1 ;;
  esac
  sql "$sudo_cmd" "$db" "INSERT OR REPLACE INTO access VALUES($values);"
  echo "granted $service -> $CLIENT${target:+ (target $target)} ($db)"
}

for s in "${SERVICES[@]}"; do
  case "$s" in
    ScreenCapture|Accessibility|ListenEvent|PostEvent) grant "$SYSTEM_DB" "$s" sudo ;;
    *) grant "$USER_DB" "$s" "" ;;
  esac
done
