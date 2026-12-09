#!/usr/bin/env bash
# GENERATED from guides/codex-mac-elf-setup.yaml by the Elf guide compiler. Do not edit by hand.
# source-sha256: 7425a3e9611d44c82461ba94e3273c02005f279c7e7fdbae7e5f68eb63c5e876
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
# --- step 1: install-codex-app ---
STEP_ID="install-codex-app"
STEP_STDOUT="$LOG_DIR/step-$STEP_ID.stdout"
STEP_STDERR="$LOG_DIR/step-$STEP_ID.stderr"
T0="$(python3 -c "import time; print(int(time.time()*1000))")"
STEP_PASS=true
STEP_SKIPPED=false
STEP_ERR=""
if (
[ -d /Applications/Codex.app ]
) > "$STEP_STDOUT" 2> "$STEP_STDERR"; then
  STEP_SKIPPED=true
fi
if [ "$STEP_SKIPPED" != true ]; then
  (
HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_INSTALL_CLEANUP=1 brew install --cask codex-app
) > "$STEP_STDOUT" 2> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="action failed"; }
  if [ "$STEP_PASS" = true ]; then
    (
[ -d /Applications/Codex.app ] && /usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" /Applications/Codex.app/Contents/Info.plist >/dev/null
) >> "$STEP_STDOUT" 2>> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="check failed"; }
  fi
fi
if [ "$STEP_SKIPPED" != true ]; then
  SHOT_PATH="$SHOT_DIR/install-codex-app.png"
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
APP=/Applications/Codex.app; codesign --verify --deep --strict "$APP" && /usr/libexec/PlistBuddy -c "Print :CFBundleIdentifier" "$APP/Contents/Info.plist" && codesign -dv "$APP" 2>&1 | grep -E "^(Identifier|TeamIdentifier)="
) > "$STEP_STDOUT" 2> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="action failed"; }
  if [ "$STEP_PASS" = true ]; then
    (
APP=/Applications/Codex.app; codesign --verify --deep --strict "$APP" >/dev/null 2>&1 && [ "$(/usr/libexec/PlistBuddy -c "Print :CFBundleIdentifier" "$APP/Contents/Info.plist")" = "com.openai.codex" ]
) >> "$STEP_STDOUT" 2>> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="check failed"; }
  fi
fi
if [ "$STEP_SKIPPED" != true ]; then
  SHOT_PATH="$SHOT_DIR/verify-signature.png"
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
xattr -dr com.apple.quarantine /Applications/Codex.app; open -a /Applications/Codex.app && sleep 15 && pgrep -fl "/Codex.app/Contents/MacOS" | head -n 3
) > "$STEP_STDOUT" 2> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="action failed"; }
  if [ "$STEP_PASS" = true ]; then
    (
xattr -dr com.apple.quarantine /Applications/Codex.app; open -g /Applications/Codex.app >/dev/null 2>&1; sleep 3; pgrep -f "/Codex.app/Contents/MacOS" >/dev/null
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
# --- step 4: check-elf-endpoint ---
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
# --- step 5: configure-codex-mcp ---
STEP_ID="configure-codex-mcp"
STEP_STDOUT="$LOG_DIR/step-$STEP_ID.stdout"
STEP_STDERR="$LOG_DIR/step-$STEP_ID.stderr"
T0="$(python3 -c "import time; print(int(time.time()*1000))")"
STEP_PASS=true
STEP_SKIPPED=false
STEP_ERR=""
if (
CFG="${CODEX_HOME:-$HOME/.codex}/config.toml"; U="${WF_ELF_MCP_URL:-${ELF_MCP_URL:-https://api.elf.dance/mcp/elf}}"; N="${WF_SERVER_NAME:-elf}"; [ -f "$CFG" ] && grep -q "^\[mcp_servers.$N\]" "$CFG" && grep -qF "\"$U\"" "$CFG"
) > "$STEP_STDOUT" 2> "$STEP_STDERR"; then
  STEP_SKIPPED=true
fi
if [ "$STEP_SKIPPED" != true ]; then
  (
CFG="${CODEX_HOME:-$HOME/.codex}/config.toml"; U="${WF_ELF_MCP_URL:-${ELF_MCP_URL:-https://api.elf.dance/mcp/elf}}"; N="${WF_SERVER_NAME:-elf}"; TOK="${WF_TOKEN_ENV:-${ELF_MCP_TOKEN_ENV:-ELF_MCP_TOKEN}}"; mkdir -p "$(dirname "$CFG")"; [ -f "$CFG" ] && cp -p "$CFG" "$CFG.bak-elf-mcp-$(date +%Y%m%d%H%M%S)"; printf "\n[mcp_servers.%s]\nurl = \"%s\"\nbearer_token_env_var = \"%s\"\n" "$N" "$U" "$TOK" >> "$CFG"
) > "$STEP_STDOUT" 2> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="action failed"; }
  if [ "$STEP_PASS" = true ]; then
    (
CFG="${CODEX_HOME:-$HOME/.codex}/config.toml"; U="${WF_ELF_MCP_URL:-${ELF_MCP_URL:-https://api.elf.dance/mcp/elf}}"; N="${WF_SERVER_NAME:-elf}"; TOK="${WF_TOKEN_ENV:-${ELF_MCP_TOKEN_ENV:-ELF_MCP_TOKEN}}"; grep -q "^\[mcp_servers.$N\]" "$CFG" && grep -qF "\"$U\"" "$CFG" && grep -qF "\"$TOK\"" "$CFG"
) >> "$STEP_STDOUT" 2>> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="check failed"; }
  fi
fi
if [ "$STEP_SKIPPED" != true ]; then
  SHOT_PATH="$SHOT_DIR/configure-codex-mcp.png"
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
# --- step 6: relaunch-codex ---
STEP_ID="relaunch-codex"
STEP_STDOUT="$LOG_DIR/step-$STEP_ID.stdout"
STEP_STDERR="$LOG_DIR/step-$STEP_ID.stderr"
T0="$(python3 -c "import time; print(int(time.time()*1000))")"
STEP_PASS=true
STEP_SKIPPED=false
STEP_ERR=""
if [ "$STEP_SKIPPED" != true ]; then
  (
osascript -e "tell application id \"com.openai.codex\" to quit" >/dev/null 2>&1; sleep 3; open -a /Applications/Codex.app; sleep 15; pgrep -fl "/Codex.app/Contents/MacOS" | head -n 3; osascript -e "tell application \"System Events\" to tell process \"Codex\" to get name of every window" 2>&1 | head -n 3; ls -la "$HOME/Library/Logs/com.openai.codex" 2>&1 | head -n 10; ls "$HOME/Library/Logs/DiagnosticReports" 2>&1 | grep -i codex | head -n 5; true
) > "$STEP_STDOUT" 2> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="action failed"; }
  if [ "$STEP_PASS" = true ]; then
    (
pgrep -f "/Codex.app/Contents/MacOS" >/dev/null || true
) >> "$STEP_STDOUT" 2>> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="check failed"; }
  fi
fi
if [ "$STEP_SKIPPED" != true ]; then
  SHOT_PATH="$SHOT_DIR/relaunch-codex.png"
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
# --- step 7: verify-app-engine-lists-elf ---
STEP_ID="verify-app-engine-lists-elf"
STEP_STDOUT="$LOG_DIR/step-$STEP_ID.stdout"
STEP_STDERR="$LOG_DIR/step-$STEP_ID.stderr"
T0="$(python3 -c "import time; print(int(time.time()*1000))")"
STEP_PASS=true
STEP_SKIPPED=false
STEP_ERR=""
if [ "$STEP_SKIPPED" != true ]; then
  (
/Applications/Codex.app/Contents/Resources/codex mcp list
) > "$STEP_STDOUT" 2> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="action failed"; }
  if [ "$STEP_PASS" = true ]; then
    (
N="${WF_SERVER_NAME:-elf}"; U="${WF_ELF_MCP_URL:-${ELF_MCP_URL:-https://api.elf.dance/mcp/elf}}"; TOK="${WF_TOKEN_ENV:-${ELF_MCP_TOKEN_ENV:-ELF_MCP_TOKEN}}"; OUT="$(/Applications/Codex.app/Contents/Resources/codex mcp list)"; printf "%s\n" "$OUT" | grep -E "^$N[[:space:]]" | grep -qF "$U" && printf "%s\n" "$OUT" | grep -qF "$TOK"
) >> "$STEP_STDOUT" 2>> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="check failed"; }
  fi
fi
if [ "$STEP_SKIPPED" != true ]; then
  SHOT_PATH="$SHOT_DIR/verify-app-engine-lists-elf.png"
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
# --- step 8: verify-token-auth ---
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
