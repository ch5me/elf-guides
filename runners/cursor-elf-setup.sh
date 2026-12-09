#!/usr/bin/env bash
# GENERATED from guides/cursor-elf-setup.yaml by the Elf guide compiler. Do not edit by hand.
# source-sha256: 5fb37565295481bcd46d2a634314163e429cb209b85492ce1bf20993808c7e57
set -uo pipefail
OUT_DIR="${GUIDE_OUT_DIR:-/tmp/guide-out}"
SHOT_DIR="$OUT_DIR/screenshots"
LOG_DIR="$OUT_DIR/logs"
mkdir -p "$OUT_DIR" "$SHOT_DIR" "$LOG_DIR"
RESULTS_FILE="$OUT_DIR/step-results.json"
export WF_ELF_MCP_URL="https://api.elf.dance/mcp/elf"
export WF_SERVER_NAME="elf"
export ELF_GUIDE_BIN_ELF_HOSTD="${ELF_GUIDE_BIN_ELF_HOSTD:-elf-hostd}"
python3 - "$RESULTS_FILE" <<'PY_INIT'
import sys
open(sys.argv[1],'w').write('[]')
PY_INIT
# --- step 1: install-cursor ---
STEP_ID="install-cursor"
STEP_STDOUT="$LOG_DIR/step-$STEP_ID.stdout"
STEP_STDERR="$LOG_DIR/step-$STEP_ID.stderr"
T0="$(python3 -c "import time; print(int(time.time()*1000))")"
STEP_PASS=true
STEP_SKIPPED=false
STEP_ERR=""
if (
for a in /Applications/*.app; do [ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$a/Contents/Info.plist" 2>/dev/null)" = "com.todesktop.230313mzl4w4u92" ] && exit 0; done; exit 1

) > "$STEP_STDOUT" 2> "$STEP_STDERR"; then
  STEP_SKIPPED=true
fi
if [ "$STEP_SKIPPED" != true ]; then
  (
brew install --cask cursor 2>&1 | tail -n 15

) > "$STEP_STDOUT" 2> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="action failed"; }
  if [ "$STEP_PASS" = true ]; then
    (
for a in /Applications/*.app; do [ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$a/Contents/Info.plist" 2>/dev/null)" = "com.todesktop.230313mzl4w4u92" ] && exit 0; done; exit 1

) >> "$STEP_STDOUT" 2>> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="check failed"; }
  fi
fi
T1="$(python3 -c "import time; print(int(time.time()*1000))" )"
python3 - "$RESULTS_FILE" "$STEP_STDERR" "$SHOT_DIR" "$STEP_ID" "$STEP_PASS" "$STEP_ERR" "$T0" "$T1" "$STEP_SKIPPED" <<'PY_REC'
import hashlib, json, os, sys
results_file, stderr_path, shot_dir, step_id, passed_raw, err, t0, t1, skipped_raw = sys.argv[1:10]
results = json.load(open(results_file))
entry = {
  "stepId": step_id,
  "passed": passed_raw == "true",
  "skipped": skipped_raw == "true",
  "durationMs": max(0, int(t1) - int(t0)),
}
if err:
  tail = open(stderr_path).read().strip()[-300:] if os.path.exists(stderr_path) else ""
  entry["error"] = f"{err}: {tail}" if tail else err
shot = os.path.join(shot_dir, f"{step_id}.png")
if os.path.exists(shot) and os.path.getsize(shot) > 0:
  data = open(shot, "rb").read()
  entry["screenshots"] = [{
    "assetId": f"shot-{step_id}",
    "sha256": hashlib.sha256(data).hexdigest(),
    "uri": f"./screenshots/{step_id}.png",
    "alt": step_id,
  }]
results.append(entry)
open(results_file, 'w').write(json.dumps(results, indent=2))
PY_REC
if [ "$STEP_PASS" != true ]; then tail -n 5 "$STEP_STDERR" >&2 2>/dev/null || true; exit 1; fi
# --- step 2: verify-signature ---
STEP_ID="verify-signature"
STEP_STDOUT="$LOG_DIR/step-$STEP_ID.stdout"
STEP_STDERR="$LOG_DIR/step-$STEP_ID.stderr"
T0="$(python3 -c "import time; print(int(time.time()*1000))")"
STEP_PASS=true
STEP_SKIPPED=false
STEP_ERR=""
if [ "$STEP_SKIPPED" != true ]; then
  (
for a in /Applications/*.app; do
  if [ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$a/Contents/Info.plist" 2>/dev/null)" = "com.todesktop.230313mzl4w4u92" ]; then
    echo "app: $a"
    echo "bundle: com.todesktop.230313mzl4w4u92"
    echo "version: $(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$a/Contents/Info.plist")"
    codesign --verify --deep --strict "$a" && echo "codesign: ok"
    codesign -dv "$a" 2>&1 | grep -E "^(Identifier|TeamIdentifier)="
  fi
done

) > "$STEP_STDOUT" 2> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="action failed"; }
  if [ "$STEP_PASS" = true ]; then
    (
for a in /Applications/*.app; do
  if [ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$a/Contents/Info.plist" 2>/dev/null)" = "com.todesktop.230313mzl4w4u92" ]; then
    codesign --verify --deep --strict "$a" && exit 0
  fi
done
exit 1

) >> "$STEP_STDOUT" 2>> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="check failed"; }
  fi
fi
T1="$(python3 -c "import time; print(int(time.time()*1000))" )"
python3 - "$RESULTS_FILE" "$STEP_STDERR" "$SHOT_DIR" "$STEP_ID" "$STEP_PASS" "$STEP_ERR" "$T0" "$T1" "$STEP_SKIPPED" <<'PY_REC'
import hashlib, json, os, sys
results_file, stderr_path, shot_dir, step_id, passed_raw, err, t0, t1, skipped_raw = sys.argv[1:10]
results = json.load(open(results_file))
entry = {
  "stepId": step_id,
  "passed": passed_raw == "true",
  "skipped": skipped_raw == "true",
  "durationMs": max(0, int(t1) - int(t0)),
}
if err:
  tail = open(stderr_path).read().strip()[-300:] if os.path.exists(stderr_path) else ""
  entry["error"] = f"{err}: {tail}" if tail else err
shot = os.path.join(shot_dir, f"{step_id}.png")
if os.path.exists(shot) and os.path.getsize(shot) > 0:
  data = open(shot, "rb").read()
  entry["screenshots"] = [{
    "assetId": f"shot-{step_id}",
    "sha256": hashlib.sha256(data).hexdigest(),
    "uri": f"./screenshots/{step_id}.png",
    "alt": step_id,
  }]
results.append(entry)
open(results_file, 'w').write(json.dumps(results, indent=2))
PY_REC
if [ "$STEP_PASS" != true ]; then tail -n 5 "$STEP_STDERR" >&2 2>/dev/null || true; exit 1; fi
# --- step 3: launch-first-run ---
STEP_ID="launch-first-run"
STEP_STDOUT="$LOG_DIR/step-$STEP_ID.stdout"
STEP_STDERR="$LOG_DIR/step-$STEP_ID.stderr"
T0="$(python3 -c "import time; print(int(time.time()*1000))")"
STEP_PASS=true
STEP_SKIPPED=false
STEP_ERR=""
if [ "$STEP_SKIPPED" != true ]; then
  (
for a in /Applications/*.app; do
  if [ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$a/Contents/Info.plist" 2>/dev/null)" = "com.todesktop.230313mzl4w4u92" ]; then
    xattr -dr com.apple.quarantine "$a" || true
    open "$a"; APP="$a"
  fi
done
sleep 25
osascript -e 'tell application id "com.todesktop.230313mzl4w4u92" to activate' >/dev/null 2>&1 || true
sleep 3
osascript -e 'tell application "System Events" to get name of every process whose background only is false' | tr ',' '\n'

) > "$STEP_STDOUT" 2> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="action failed"; }
  if [ "$STEP_PASS" = true ]; then
    (
pgrep -f "Contents/MacOS/(Cursor|Grok Build)" >/dev/null || pgrep -f "com.todesktop.230313mzl4w4u92" >/dev/null || pgrep -fl "Applications/.*(Cursor|Grok)" >/dev/null

) >> "$STEP_STDOUT" 2>> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="check failed"; }
  fi
fi
if [ "$STEP_SKIPPED" != true ]; then
  SHOT_PATH="$SHOT_DIR/launch-first-run.png"
  uid="$(id -u)"
  launchctl asuser "$uid" /usr/sbin/screencapture -x "$SHOT_PATH" >/dev/null 2>&1 || /usr/sbin/screencapture -x "$SHOT_PATH" >/dev/null 2>&1 || true
fi
T1="$(python3 -c "import time; print(int(time.time()*1000))" )"
python3 - "$RESULTS_FILE" "$STEP_STDERR" "$SHOT_DIR" "$STEP_ID" "$STEP_PASS" "$STEP_ERR" "$T0" "$T1" "$STEP_SKIPPED" <<'PY_REC'
import hashlib, json, os, sys
results_file, stderr_path, shot_dir, step_id, passed_raw, err, t0, t1, skipped_raw = sys.argv[1:10]
results = json.load(open(results_file))
entry = {
  "stepId": step_id,
  "passed": passed_raw == "true",
  "skipped": skipped_raw == "true",
  "durationMs": max(0, int(t1) - int(t0)),
}
if err:
  tail = open(stderr_path).read().strip()[-300:] if os.path.exists(stderr_path) else ""
  entry["error"] = f"{err}: {tail}" if tail else err
shot = os.path.join(shot_dir, f"{step_id}.png")
if os.path.exists(shot) and os.path.getsize(shot) > 0:
  data = open(shot, "rb").read()
  entry["screenshots"] = [{
    "assetId": f"shot-{step_id}",
    "sha256": hashlib.sha256(data).hexdigest(),
    "uri": f"./screenshots/{step_id}.png",
    "alt": step_id,
  }]
results.append(entry)
open(results_file, 'w').write(json.dumps(results, indent=2))
PY_REC
if [ "$STEP_PASS" != true ]; then tail -n 5 "$STEP_STDERR" >&2 2>/dev/null || true; exit 1; fi
# --- step 4: configure-cursor-mcp ---
STEP_ID="configure-cursor-mcp"
STEP_STDOUT="$LOG_DIR/step-$STEP_ID.stdout"
STEP_STDERR="$LOG_DIR/step-$STEP_ID.stderr"
T0="$(python3 -c "import time; print(int(time.time()*1000))")"
STEP_PASS=true
STEP_SKIPPED=false
STEP_ERR=""
if (
CFG="${CURSOR_MCP_JSON:-$HOME/.cursor/mcp.json}"; U="${WF_ELF_MCP_URL:-${ELF_MCP_URL:-https://api.elf.dance/mcp/elf}}"; N="${WF_SERVER_NAME:-elf}"
[ -f "$CFG" ] && python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); s=(d.get("mcpServers") or {}).get(sys.argv[2]) or {}; sys.exit(0 if s.get("url")==sys.argv[3] and (s.get("headers") or {}).get("Authorization")=="Bearer ${env:ELF_MCP_TOKEN}" else 1)' "$CFG" "$N" "$U"

) > "$STEP_STDOUT" 2> "$STEP_STDERR"; then
  STEP_SKIPPED=true
fi
if [ "$STEP_SKIPPED" != true ]; then
  (
CFG="${CURSOR_MCP_JSON:-$HOME/.cursor/mcp.json}"
U="${WF_ELF_MCP_URL:-${ELF_MCP_URL:-https://api.elf.dance/mcp/elf}}"
N="${WF_SERVER_NAME:-elf}"
mkdir -p "$(dirname "$CFG")"
[ -f "$CFG" ] && cp -p "$CFG" "$CFG.bak-elf-mcp-$(date +%Y%m%d%H%M%S)"
python3 - "$CFG" "$N" "$U" <<'PY'
import json, os, sys
p, n, u = sys.argv[1:4]
d = json.load(open(p)) if os.path.exists(p) and os.path.getsize(p) else {}
d.setdefault("mcpServers", {})[n] = {"url": u, "headers": {"Authorization": "Bearer ${env:ELF_MCP_TOKEN}"}}
tmp = p + ".tmp"
json.dump(d, open(tmp, "w"), indent=2)
os.replace(tmp, p)
PY
python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); print("mcpServers:", list(d["mcpServers"]))' "$CFG"

) > "$STEP_STDOUT" 2> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="action failed"; }
  if [ "$STEP_PASS" = true ]; then
    (
CFG="${CURSOR_MCP_JSON:-$HOME/.cursor/mcp.json}"; U="${WF_ELF_MCP_URL:-${ELF_MCP_URL:-https://api.elf.dance/mcp/elf}}"; N="${WF_SERVER_NAME:-elf}"
[ -f "$CFG" ] && python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); s=(d.get("mcpServers") or {}).get(sys.argv[2]) or {}; sys.exit(0 if s.get("url")==sys.argv[3] and (s.get("headers") or {}).get("Authorization")=="Bearer ${env:ELF_MCP_TOKEN}" else 1)' "$CFG" "$N" "$U"

) >> "$STEP_STDOUT" 2>> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="check failed"; }
  fi
fi
if [ "$STEP_SKIPPED" != true ]; then
  SHOT_PATH="$SHOT_DIR/configure-cursor-mcp.png"
  uid="$(id -u)"
  launchctl asuser "$uid" /usr/sbin/screencapture -x "$SHOT_PATH" >/dev/null 2>&1 || /usr/sbin/screencapture -x "$SHOT_PATH" >/dev/null 2>&1 || true
fi
T1="$(python3 -c "import time; print(int(time.time()*1000))" )"
python3 - "$RESULTS_FILE" "$STEP_STDERR" "$SHOT_DIR" "$STEP_ID" "$STEP_PASS" "$STEP_ERR" "$T0" "$T1" "$STEP_SKIPPED" <<'PY_REC'
import hashlib, json, os, sys
results_file, stderr_path, shot_dir, step_id, passed_raw, err, t0, t1, skipped_raw = sys.argv[1:10]
results = json.load(open(results_file))
entry = {
  "stepId": step_id,
  "passed": passed_raw == "true",
  "skipped": skipped_raw == "true",
  "durationMs": max(0, int(t1) - int(t0)),
}
if err:
  tail = open(stderr_path).read().strip()[-300:] if os.path.exists(stderr_path) else ""
  entry["error"] = f"{err}: {tail}" if tail else err
shot = os.path.join(shot_dir, f"{step_id}.png")
if os.path.exists(shot) and os.path.getsize(shot) > 0:
  data = open(shot, "rb").read()
  entry["screenshots"] = [{
    "assetId": f"shot-{step_id}",
    "sha256": hashlib.sha256(data).hexdigest(),
    "uri": f"./screenshots/{step_id}.png",
    "alt": step_id,
  }]
results.append(entry)
open(results_file, 'w').write(json.dumps(results, indent=2))
PY_REC
if [ "$STEP_PASS" != true ]; then tail -n 5 "$STEP_STDERR" >&2 2>/dev/null || true; exit 1; fi
# --- step 5: relaunch-and-confirm-pickup ---
STEP_ID="relaunch-and-confirm-pickup"
STEP_STDOUT="$LOG_DIR/step-$STEP_ID.stdout"
STEP_STDERR="$LOG_DIR/step-$STEP_ID.stderr"
T0="$(python3 -c "import time; print(int(time.time()*1000))")"
STEP_PASS=true
STEP_SKIPPED=false
STEP_ERR=""
if [ "$STEP_SKIPPED" != true ]; then
  (
osascript -e 'tell application id "com.todesktop.230313mzl4w4u92" to quit' >/dev/null 2>&1 || true
sleep 5
pkill -f "com.todesktop.230313mzl4w4u92" >/dev/null 2>&1 || true
for a in /Applications/*.app; do
  [ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$a/Contents/Info.plist" 2>/dev/null)" = "com.todesktop.230313mzl4w4u92" ] && open "$a"
done
LOGS="$HOME/Library/Application Support/Cursor/logs"
for i in $(seq 1 24); do
  sleep 5
  if find "$LOGS" -name 'mcp-server-user-elf*.log' 2>/dev/null | grep -q .; then break; fi
  if grep -rIl 'user-elf' "$LOGS" 2>/dev/null | grep -q .; then break; fi
done
osascript -e 'tell application id "com.todesktop.230313mzl4w4u92" to activate' >/dev/null 2>&1 || true
sleep 3
echo "--- Cursor MCP log files mentioning elf"
find "$LOGS" -name '*mcp*' 2>/dev/null | sed "s#$HOME#~#" | head -20 || true
echo "--- elf lines (no secrets are logged)"
grep -rhI -E 'user-elf|serverName="elf"' "$LOGS" 2>/dev/null | head -8 || true

) > "$STEP_STDOUT" 2> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="action failed"; }
  if [ "$STEP_PASS" = true ]; then
    (
LOGS="$HOME/Library/Application Support/Cursor/logs"
find "$LOGS" -name 'mcp-server-user-elf*.log' 2>/dev/null | grep -q . || grep -rIq -E 'user-elf|serverName="elf"' "$LOGS" 2>/dev/null

) >> "$STEP_STDOUT" 2>> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="check failed"; }
  fi
fi
if [ "$STEP_SKIPPED" != true ]; then
  SHOT_PATH="$SHOT_DIR/relaunch-and-confirm-pickup.png"
  uid="$(id -u)"
  launchctl asuser "$uid" /usr/sbin/screencapture -x "$SHOT_PATH" >/dev/null 2>&1 || /usr/sbin/screencapture -x "$SHOT_PATH" >/dev/null 2>&1 || true
fi
T1="$(python3 -c "import time; print(int(time.time()*1000))" )"
python3 - "$RESULTS_FILE" "$STEP_STDERR" "$SHOT_DIR" "$STEP_ID" "$STEP_PASS" "$STEP_ERR" "$T0" "$T1" "$STEP_SKIPPED" <<'PY_REC'
import hashlib, json, os, sys
results_file, stderr_path, shot_dir, step_id, passed_raw, err, t0, t1, skipped_raw = sys.argv[1:10]
results = json.load(open(results_file))
entry = {
  "stepId": step_id,
  "passed": passed_raw == "true",
  "skipped": skipped_raw == "true",
  "durationMs": max(0, int(t1) - int(t0)),
}
if err:
  tail = open(stderr_path).read().strip()[-300:] if os.path.exists(stderr_path) else ""
  entry["error"] = f"{err}: {tail}" if tail else err
shot = os.path.join(shot_dir, f"{step_id}.png")
if os.path.exists(shot) and os.path.getsize(shot) > 0:
  data = open(shot, "rb").read()
  entry["screenshots"] = [{
    "assetId": f"shot-{step_id}",
    "sha256": hashlib.sha256(data).hexdigest(),
    "uri": f"./screenshots/{step_id}.png",
    "alt": step_id,
  }]
results.append(entry)
open(results_file, 'w').write(json.dumps(results, indent=2))
PY_REC
if [ "$STEP_PASS" != true ]; then tail -n 5 "$STEP_STDERR" >&2 2>/dev/null || true; exit 1; fi
# --- step 6: verify-live-connection ---
STEP_ID="verify-live-connection"
STEP_STDOUT="$LOG_DIR/step-$STEP_ID.stdout"
STEP_STDERR="$LOG_DIR/step-$STEP_ID.stderr"
T0="$(python3 -c "import time; print(int(time.time()*1000))")"
STEP_PASS=true
STEP_SKIPPED=false
STEP_ERR=""
if (
[ -z "${ELF_MCP_TOKEN:-}" ]
) > "$STEP_STDOUT" 2> "$STEP_STDERR"; then
  STEP_SKIPPED=true
fi
if [ "$STEP_SKIPPED" != true ]; then
  (
U="${WF_ELF_MCP_URL:-${ELF_MCP_URL:-https://api.elf.dance/mcp/elf}}"
code="$(curl -s -o /dev/null -m 20 -w '%{http_code}' -X POST "$U" -H "Authorization: Bearer ${ELF_MCP_TOKEN}" -H 'Content-Type: application/json' -H 'Accept: application/json, text/event-stream' -d '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"elf-guide","version":"1"}}}')"
echo "initialize HTTP $code"
case "$code" in 2*) exit 0 ;; *) exit 1 ;; esac

) > "$STEP_STDOUT" 2> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="action failed"; }
  if [ "$STEP_PASS" = true ]; then
    (
true
) >> "$STEP_STDOUT" 2>> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="check failed"; }
  fi
fi
T1="$(python3 -c "import time; print(int(time.time()*1000))" )"
python3 - "$RESULTS_FILE" "$STEP_STDERR" "$SHOT_DIR" "$STEP_ID" "$STEP_PASS" "$STEP_ERR" "$T0" "$T1" "$STEP_SKIPPED" <<'PY_REC'
import hashlib, json, os, sys
results_file, stderr_path, shot_dir, step_id, passed_raw, err, t0, t1, skipped_raw = sys.argv[1:10]
results = json.load(open(results_file))
entry = {
  "stepId": step_id,
  "passed": passed_raw == "true",
  "skipped": skipped_raw == "true",
  "durationMs": max(0, int(t1) - int(t0)),
}
if err:
  tail = open(stderr_path).read().strip()[-300:] if os.path.exists(stderr_path) else ""
  entry["error"] = f"{err}: {tail}" if tail else err
shot = os.path.join(shot_dir, f"{step_id}.png")
if os.path.exists(shot) and os.path.getsize(shot) > 0:
  data = open(shot, "rb").read()
  entry["screenshots"] = [{
    "assetId": f"shot-{step_id}",
    "sha256": hashlib.sha256(data).hexdigest(),
    "uri": f"./screenshots/{step_id}.png",
    "alt": step_id,
  }]
results.append(entry)
open(results_file, 'w').write(json.dumps(results, indent=2))
PY_REC
if [ "$STEP_PASS" != true ]; then tail -n 5 "$STEP_STDERR" >&2 2>/dev/null || true; exit 1; fi
exit 0
