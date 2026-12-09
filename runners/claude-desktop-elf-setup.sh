#!/usr/bin/env bash
# GENERATED from guides/claude-desktop-elf-setup.yaml by the Elf guide compiler. Do not edit by hand.
# source-sha256: ccee02188ba641ee55d2124b726fcf23890d44a4c7506dfa570f86e71ccd05c4
set -uo pipefail
OUT_DIR="${GUIDE_OUT_DIR:-/tmp/guide-out}"
SHOT_DIR="$OUT_DIR/screenshots"
LOG_DIR="$OUT_DIR/logs"
mkdir -p "$OUT_DIR" "$SHOT_DIR" "$LOG_DIR"
RESULTS_FILE="$OUT_DIR/step-results.json"
export WF_ELF_MCP_URL="https://api.elf.dance/mcp/elf"
export WF_TOKEN_ENV="ELF_MCP_TOKEN"
export WF_SERVER_NAME="elf"
export ELF_GUIDE_BIN_ELF_HOSTD="${ELF_GUIDE_BIN_ELF_HOSTD:-elf-hostd}"
python3 - "$RESULTS_FILE" <<'PY_INIT'
import sys
open(sys.argv[1],'w').write('[]')
PY_INIT
# --- step 1: install-claude-desktop ---
STEP_ID="install-claude-desktop"
STEP_STDOUT="$LOG_DIR/step-$STEP_ID.stdout"
STEP_STDERR="$LOG_DIR/step-$STEP_ID.stderr"
T0="$(python3 -c "import time; print(int(time.time()*1000))")"
STEP_PASS=true
STEP_SKIPPED=false
STEP_ERR=""
if (
codesign --verify --deep --strict /Applications/Claude.app >/dev/null 2>&1
) > "$STEP_STDOUT" 2> "$STEP_STDERR"; then
  STEP_SKIPPED=true
fi
if [ "$STEP_SKIPPED" != true ]; then
  (
brew install --cask claude
) > "$STEP_STDOUT" 2> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="action failed"; }
  if [ "$STEP_PASS" = true ]; then
    (
APP=/Applications/Claude.app; codesign --verify --deep --strict "$APP" && /usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" "$APP/Contents/Info.plist" && [ "$(/usr/libexec/PlistBuddy -c "Print :CFBundleIdentifier" "$APP/Contents/Info.plist")" = "com.anthropic.claudefordesktop" ]
) >> "$STEP_STDOUT" 2>> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="check failed"; }
  fi
fi
if [ "$STEP_SKIPPED" != true ]; then
  SHOT_PATH="$SHOT_DIR/install-claude-desktop.png"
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
# --- step 2: launch-claude-first-run ---
STEP_ID="launch-claude-first-run"
STEP_STDOUT="$LOG_DIR/step-$STEP_ID.stdout"
STEP_STDERR="$LOG_DIR/step-$STEP_ID.stderr"
T0="$(python3 -c "import time; print(int(time.time()*1000))")"
STEP_PASS=true
STEP_SKIPPED=false
STEP_ERR=""
if [ "$STEP_SKIPPED" != true ]; then
  (
xattr -dr com.apple.quarantine /Applications/Claude.app; open -a /Applications/Claude.app; sleep 15
) > "$STEP_STDOUT" 2> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="action failed"; }
  if [ "$STEP_PASS" = true ]; then
    (
pgrep -f "/Claude.app/Contents/MacOS/Claude" >/dev/null
) >> "$STEP_STDOUT" 2>> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="check failed"; }
  fi
fi
if [ "$STEP_SKIPPED" != true ]; then
  SHOT_PATH="$SHOT_DIR/launch-claude-first-run.png"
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
# --- step 3: check-elf-endpoint ---
STEP_ID="check-elf-endpoint"
STEP_STDOUT="$LOG_DIR/step-$STEP_ID.stdout"
STEP_STDERR="$LOG_DIR/step-$STEP_ID.stderr"
T0="$(python3 -c "import time; print(int(time.time()*1000))")"
STEP_PASS=true
STEP_SKIPPED=false
STEP_ERR=""
if [ "$STEP_SKIPPED" != true ]; then
  (
U="${WF_ELF_MCP_URL:-${ELF_MCP_URL:-https://api.elf.dance/mcp/elf}}"; curl -s -o /dev/null -m 15 -w "%{http_code}\n" "$U"
) > "$STEP_STDOUT" 2> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="action failed"; }
  if [ "$STEP_PASS" = true ]; then
    (
U="${WF_ELF_MCP_URL:-${ELF_MCP_URL:-https://api.elf.dance/mcp/elf}}"; code="$(curl -s -o /dev/null -m 15 -w "%{http_code}" "$U" || echo 000)"; case "$code" in 000|5*) exit 1 ;; esac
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
# --- step 4: configure-elf-mcp ---
STEP_ID="configure-elf-mcp"
STEP_STDOUT="$LOG_DIR/step-$STEP_ID.stdout"
STEP_STDERR="$LOG_DIR/step-$STEP_ID.stderr"
T0="$(python3 -c "import time; print(int(time.time()*1000))")"
STEP_PASS=true
STEP_SKIPPED=false
STEP_ERR=""
if (
CFG="${CLAUDE_DESKTOP_CONFIG:-$HOME/Library/Application Support/Claude/claude_desktop_config.json}"; U="${WF_ELF_MCP_URL:-${ELF_MCP_URL:-https://api.elf.dance/mcp/elf}}"; N="${WF_SERVER_NAME:-elf}"; TOK="${WF_TOKEN_ENV:-${ELF_MCP_TOKEN_ENV:-ELF_MCP_TOKEN}}"; [ -f "$CFG" ] && python3 -c "import json,sys; d=json.load(open(sys.argv[1])); s=(d.get(\"mcpServers\") or {}).get(sys.argv[2]) or {}; a=\" \".join(s.get(\"args\") or []); sys.exit(0 if s.get(\"command\")==\"sh\" and sys.argv[3] in a and sys.argv[4] in a else 1)" "$CFG" "$N" "$U" "$TOK"
) > "$STEP_STDOUT" 2> "$STEP_STDERR"; then
  STEP_SKIPPED=true
fi
if [ "$STEP_SKIPPED" != true ]; then
  (
CFG="${CLAUDE_DESKTOP_CONFIG:-$HOME/Library/Application Support/Claude/claude_desktop_config.json}"; U="${WF_ELF_MCP_URL:-${ELF_MCP_URL:-https://api.elf.dance/mcp/elf}}"; N="${WF_SERVER_NAME:-elf}"; TOK="${WF_TOKEN_ENV:-${ELF_MCP_TOKEN_ENV:-ELF_MCP_TOKEN}}"; mkdir -p "$(dirname "$CFG")"; [ -f "$CFG" ] && cp -p "$CFG" "$CFG.bak-elf-mcp-$(date +%Y%m%d%H%M%S)"; python3 -c "import json,os,sys; p,n,u,t=sys.argv[1:5]; d=json.load(open(p)) if os.path.exists(p) and os.path.getsize(p) else {}; cmd=chr(101)+\"xec npx -y mcp-remote \"+u+\" --header \"+chr(34)+\"Authorization: Bearer \"+chr(36)+t+chr(34); d.setdefault(\"mcpServers\",{})[n]={\"command\":\"sh\",\"args\":[\"-c\",cmd]}; tmp=p+\".tmp\"; json.dump(d,open(tmp,\"w\"),indent=2); os.replace(tmp,p)" "$CFG" "$N" "$U" "$TOK"
) > "$STEP_STDOUT" 2> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="action failed"; }
  if [ "$STEP_PASS" = true ]; then
    (
CFG="${CLAUDE_DESKTOP_CONFIG:-$HOME/Library/Application Support/Claude/claude_desktop_config.json}"; U="${WF_ELF_MCP_URL:-${ELF_MCP_URL:-https://api.elf.dance/mcp/elf}}"; N="${WF_SERVER_NAME:-elf}"; TOK="${WF_TOKEN_ENV:-${ELF_MCP_TOKEN_ENV:-ELF_MCP_TOKEN}}"; python3 -c "import json,sys; d=json.load(open(sys.argv[1])); s=d[\"mcpServers\"][sys.argv[2]]; a=\" \".join(s[\"args\"]); assert s[\"command\"]==\"sh\" and sys.argv[3] in a and (chr(36)+sys.argv[4]) in a; print(a.replace(sys.argv[3],\"<elf-url>\"))" "$CFG" "$N" "$U" "$TOK"
) >> "$STEP_STDOUT" 2>> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="check failed"; }
  fi
fi
if [ "$STEP_SKIPPED" != true ]; then
  SHOT_PATH="$SHOT_DIR/configure-elf-mcp.png"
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
# --- step 5: relaunch-and-verify-pickup ---
STEP_ID="relaunch-and-verify-pickup"
STEP_STDOUT="$LOG_DIR/step-$STEP_ID.stdout"
STEP_STDERR="$LOG_DIR/step-$STEP_ID.stderr"
T0="$(python3 -c "import time; print(int(time.time()*1000))")"
STEP_PASS=true
STEP_SKIPPED=false
STEP_ERR=""
if [ "$STEP_SKIPPED" != true ]; then
  (
osascript -e "tell application \"Claude\" to quit" || true; sleep 5; open -a /Applications/Claude.app; sleep 25; ls -la "$HOME/Library/Logs/Claude" 2>&1 | sed "s/$USER/user/g"; grep -il "${WF_SERVER_NAME:-elf}" "$HOME"/Library/Logs/Claude/*.log 2>&1 | sed "s/$USER/user/g"
) > "$STEP_STDOUT" 2> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="action failed"; }
  if [ "$STEP_PASS" = true ]; then
    (
pgrep -f "/Claude.app/Contents/MacOS/Claude" >/dev/null && grep -il "${WF_SERVER_NAME:-elf}" "$HOME"/Library/Logs/Claude/*.log >/dev/null
) >> "$STEP_STDOUT" 2>> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="check failed"; }
  fi
fi
if [ "$STEP_SKIPPED" != true ]; then
  SHOT_PATH="$SHOT_DIR/relaunch-and-verify-pickup.png"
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
# --- step 6: verify-token-auth ---
STEP_ID="verify-token-auth"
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
TOK="${WF_TOKEN_ENV:-${ELF_MCP_TOKEN_ENV:-ELF_MCP_TOKEN}}"; U="${WF_ELF_MCP_URL:-${ELF_MCP_URL:-https://api.elf.dance/mcp/elf}}"; curl -s -o /dev/null -m 15 -w "%{http_code}\n" -H "Authorization: Bearer $(printenv "$TOK")" "$U"
) > "$STEP_STDOUT" 2> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="action failed"; }
  if [ "$STEP_PASS" = true ]; then
    (
TOK="${WF_TOKEN_ENV:-${ELF_MCP_TOKEN_ENV:-ELF_MCP_TOKEN}}"; U="${WF_ELF_MCP_URL:-${ELF_MCP_URL:-https://api.elf.dance/mcp/elf}}"; code="$(curl -s -o /dev/null -m 15 -w "%{http_code}" -H "Authorization: Bearer $(printenv "$TOK")" "$U" || echo 000)"; case "$code" in 000|401|403|5*) exit 1 ;; esac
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
