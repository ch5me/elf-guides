#!/usr/bin/env bash
# GENERATED from guides/elf-mac-app-install.yaml by the Elf guide compiler. Do not edit by hand.
# source-sha256: b74bcf7ba60f30aa0036251652d1beed9bb1b2c5fcb3cee5eb5d9a83b31c4610
set -uo pipefail
OUT_DIR="${GUIDE_OUT_DIR:-/tmp/guide-out}"
SHOT_DIR="$OUT_DIR/screenshots"
LOG_DIR="$OUT_DIR/logs"
mkdir -p "$OUT_DIR" "$SHOT_DIR" "$LOG_DIR"
RESULTS_FILE="$OUT_DIR/step-results.json"
export WF_ELF_UPDATES_URL="https://updates.elf.dance/bb/staging/latest-mac.yml"
export WF_ELF_DMG_URL="https://updates.elf.dance/elf/production/Elf-arm64.dmg"
export WF_ELF_WEB_URL="https://app.elf.dance"
export ELF_GUIDE_BIN_ELF_HOSTD="${ELF_GUIDE_BIN_ELF_HOSTD:-elf-hostd}"
python3 - "$RESULTS_FILE" <<'PY_INIT'
import sys
open(sys.argv[1],'w').write('[]')
PY_INIT
# --- step 1: fetch-release-manifest ---
STEP_ID="fetch-release-manifest"
STEP_STDOUT="$LOG_DIR/step-$STEP_ID.stdout"
STEP_STDERR="$LOG_DIR/step-$STEP_ID.stderr"
T0="$(python3 -c "import time; print(int(time.time()*1000))")"
STEP_PASS=true
STEP_SKIPPED=false
STEP_ERR=""
if [ "$STEP_SKIPPED" != true ]; then
  (
curl -fsSL -m 15 "${WF_ELF_UPDATES_URL:-${ELF_UPDATES_URL:-https://updates.elf.dance/bb/staging/latest-mac.yml}}" | head -n 12
) > "$STEP_STDOUT" 2> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="action failed"; }
  if [ "$STEP_PASS" = true ]; then
    (
curl -fsSL -m 15 "${WF_ELF_UPDATES_URL:-${ELF_UPDATES_URL:-https://updates.elf.dance/bb/staging/latest-mac.yml}}" | grep -q "^version:"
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
# --- step 2: download-and-verify-dmg ---
STEP_ID="download-and-verify-dmg"
STEP_STDOUT="$LOG_DIR/step-$STEP_ID.stdout"
STEP_STDERR="$LOG_DIR/step-$STEP_ID.stderr"
T0="$(python3 -c "import time; print(int(time.time()*1000))")"
STEP_PASS=true
STEP_SKIPPED=false
STEP_ERR=""
if (
DMG="$HOME/.cache/elf-install/Elf.dmg"; [ -s "$DMG" ] && hdiutil verify "$DMG" >/dev/null 2>&1
) > "$STEP_STDOUT" 2> "$STEP_STDERR"; then
  STEP_SKIPPED=true
fi
if [ "$STEP_SKIPPED" != true ]; then
  (
mkdir -p "$HOME/.cache/elf-install" && DMG="$HOME/.cache/elf-install/Elf.dmg" && curl -fsSL -o "$DMG" "${WF_ELF_DMG_URL:-${ELF_DMG_URL:-https://updates.elf.dance/elf/production/Elf-arm64.dmg}}"
) > "$STEP_STDOUT" 2> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="action failed"; }
  if [ "$STEP_PASS" = true ]; then
    (
DMG="$HOME/.cache/elf-install/Elf.dmg"; [ -s "$DMG" ] && shasum -a 256 "$DMG" >/dev/null
) >> "$STEP_STDOUT" 2>> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="check failed"; }
  fi
fi
if [ "$STEP_SKIPPED" != true ]; then
  SHOT_PATH="$SHOT_DIR/download-and-verify-dmg.png"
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
# --- step 3: mount-and-install-app ---
STEP_ID="mount-and-install-app"
STEP_STDOUT="$LOG_DIR/step-$STEP_ID.stdout"
STEP_STDERR="$LOG_DIR/step-$STEP_ID.stderr"
T0="$(python3 -c "import time; print(int(time.time()*1000))")"
STEP_PASS=true
STEP_SKIPPED=false
STEP_ERR=""
if (
APP="${ELF_APP_PATH:-/Applications/Elf.app}"; [ -d "$APP" ] && codesign --verify --deep --strict "$APP" >/dev/null 2>&1
) > "$STEP_STDOUT" 2> "$STEP_STDERR"; then
  STEP_SKIPPED=true
fi
if [ "$STEP_SKIPPED" != true ]; then
  (
DMG="$HOME/.cache/elf-install/Elf.dmg"; APP="${ELF_APP_PATH:-/Applications/Elf.app}"; MNT=$(hdiutil attach "$DMG" -nobrowse -readonly | awk "/\\/Volumes\\//{print substr(\$0, index(\$0,\$3))}" | tail -n 1); [ -n "$MNT" ] && rm -rf "$APP" && ditto "$MNT/Elf.app" "$APP" && hdiutil detach "$MNT" >/dev/null 2>&1 || true
) > "$STEP_STDOUT" 2> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="action failed"; }
  if [ "$STEP_PASS" = true ]; then
    (
APP="${ELF_APP_PATH:-/Applications/Elf.app}"; [ -d "$APP" ] && codesign --verify --deep --strict "$APP" >/dev/null 2>&1
) >> "$STEP_STDOUT" 2>> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="check failed"; }
  fi
fi
if [ "$STEP_SKIPPED" != true ]; then
  SHOT_PATH="$SHOT_DIR/mount-and-install-app.png"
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
# --- step 4: launch-and-verify-brand ---
STEP_ID="launch-and-verify-brand"
STEP_STDOUT="$LOG_DIR/step-$STEP_ID.stdout"
STEP_STDERR="$LOG_DIR/step-$STEP_ID.stderr"
T0="$(python3 -c "import time; print(int(time.time()*1000))")"
STEP_PASS=true
STEP_SKIPPED=false
STEP_ERR=""
if [ "$STEP_SKIPPED" != true ]; then
  (
APP="${ELF_APP_PATH:-/Applications/Elf.app}"; /usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" "$APP/Contents/Info.plist" && open -a "$APP"
) > "$STEP_STDOUT" 2> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="action failed"; }
  if [ "$STEP_PASS" = true ]; then
    (
APP="${ELF_APP_PATH:-/Applications/Elf.app}"; [ -f "$APP/Contents/Info.plist" ] && open -g "$APP" >/dev/null 2>&1 && sleep 2 && pgrep -f "/Elf.app/" >/dev/null
) >> "$STEP_STDOUT" 2>> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="check failed"; }
  fi
fi
if [ "$STEP_SKIPPED" != true ]; then
  SHOT_PATH="$SHOT_DIR/launch-and-verify-brand.png"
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
# --- step 5: complete-first-launch-onboarding ---
STEP_ID="complete-first-launch-onboarding"
STEP_STDOUT="$LOG_DIR/step-$STEP_ID.stdout"
STEP_STDERR="$LOG_DIR/step-$STEP_ID.stderr"
T0="$(python3 -c "import time; print(int(time.time()*1000))")"
STEP_PASS=true
STEP_SKIPPED=false
STEP_ERR=""
if [ "$STEP_SKIPPED" != true ]; then
  (
open -a "${ELF_APP_PATH:-/Applications/Elf.app}" && pgrep -f "/Elf.app/" && if [ -n "${ELF_GUIDE_SIGN_IN:-}" ]; then bash "$ELF_GUIDE_SIGN_IN"; fi
) > "$STEP_STDOUT" 2> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="action failed"; }
  if [ "$STEP_PASS" = true ]; then
    (
APP="${ELF_APP_PATH:-/Applications/Elf.app}"; NAME=Elf; [ "${ELF_DESKTOP_STAGING:-0}" = 1 ] && NAME="Elf Staging"; DATA="${ELF_ACCOUNT_DATA_DIR:-$HOME/Library/Application Support/$NAME}"; pgrep -f "$APP/Contents/MacOS/Elf" >/dev/null && [ -s "$DATA/elf-account.bin" ]
) >> "$STEP_STDOUT" 2>> "$STEP_STDERR" || { STEP_PASS=false; STEP_ERR="check failed"; }
  fi
fi
if [ "$STEP_SKIPPED" != true ]; then
  SHOT_PATH="$SHOT_DIR/complete-first-launch-onboarding.png"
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
exit 0
