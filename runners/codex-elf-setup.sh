#!/usr/bin/env bash
# GENERATED from guides/codex-elf-setup.yaml by the Elf guide compiler. Do not edit by hand.
# source-sha256: 79763e7f88258d1846c7e26c9fe1ed30ecc3a5b7fcab1b470ad16cb942274da2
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
# --- step 1: install-codex-cli ---
STEP_ID="install-codex-cli"
STEP_STDOUT="$LOG_DIR/step-$STEP_ID.stdout"
STEP_STDERR="$LOG_DIR/step-$STEP_ID.stderr"
T0="$(python3 -c "import time; print(int(time.time()*1000))")"
STEP_PASS=true
STEP_SKIPPED=false
STEP_ERR=""
if (
command -v codex >/dev/null 2>&1
) > "$STEP_STDOUT" 2> "$STEP_STDERR"; then
  STEP_SKIPPED=true
fi
if [ "$STEP_SKIPPED" != true ]; then
  (
npm install -g @openai/codex
) > "$STEP_STDOUT" 2> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="action failed"; }
  if [ "$STEP_PASS" = true ]; then
    (
command -v codex >/dev/null && codex --version
) >> "$STEP_STDOUT" 2>> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="check failed"; }
  fi
fi
if [ "$STEP_SKIPPED" != true ]; then
  SHOT_PATH="$SHOT_DIR/install-codex-cli.png"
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
# --- step 2: check-elf-endpoint ---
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
# --- step 3: configure-codex-mcp ---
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
CFG="${CODEX_HOME:-$HOME/.codex}/config.toml"; U="${WF_ELF_MCP_URL:-${ELF_MCP_URL:-https://api.elf.dance/mcp/elf}}"; N="${WF_SERVER_NAME:-elf}"; TOK="${WF_TOKEN_ENV:-${ELF_MCP_TOKEN_ENV:-ELF_MCP_TOKEN}}"; [ -f "$CFG" ] && cp -p "$CFG" "$CFG.bak-elf-mcp-$(date +%Y%m%d%H%M%S)"; codex mcp remove "$N" >/dev/null 2>&1 || true; codex mcp add "$N" --url "$U" --bearer-token-env-var "$TOK"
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
# --- step 4: verify-codex-lists-elf ---
STEP_ID="verify-codex-lists-elf"
STEP_STDOUT="$LOG_DIR/step-$STEP_ID.stdout"
STEP_STDERR="$LOG_DIR/step-$STEP_ID.stderr"
T0="$(python3 -c "import time; print(int(time.time()*1000))")"
STEP_PASS=true
STEP_SKIPPED=false
STEP_ERR=""
if [ "$STEP_SKIPPED" != true ]; then
  (
codex mcp list
) > "$STEP_STDOUT" 2> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="action failed"; }
  if [ "$STEP_PASS" = true ]; then
    (
N="${WF_SERVER_NAME:-elf}"; U="${WF_ELF_MCP_URL:-${ELF_MCP_URL:-https://api.elf.dance/mcp/elf}}"; OUT="$(codex mcp list)"; printf "%s\n" "$OUT" | grep -q "^$N\b" && printf "%s\n" "$OUT" | grep -qF "$U"
) >> "$STEP_STDOUT" 2>> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="check failed"; }
  fi
fi
if [ "$STEP_SKIPPED" != true ]; then
  SHOT_PATH="$SHOT_DIR/verify-codex-lists-elf.png"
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
# --- step 5: verify-token-auth ---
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
