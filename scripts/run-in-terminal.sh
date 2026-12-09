#!/usr/bin/env bash
# CI-only: runs on the disposable GitHub macOS runner, never on a developer machine.
# Run runners/$GUIDE.sh inside a visible, frontmost Terminal window so the screen recording
# shows each step's commands and output. Secrets reach the window only through a 0600 env file
# that is deleted right after it is sourced; values are never echoed.
# Env in: GUIDE, GUIDE_OUT_DIR, GITHUB_WORKSPACE, plus any of VARS below.
set -uo pipefail
: "${GUIDE:?}" "${GUIDE_OUT_DIR:?}"
WS="${GITHUB_WORKSPACE:-$PWD}"
VARS="GUIDE GUIDE_OUT_DIR ELF_GUIDE_SIGN_IN ELF_TEST_EMAIL MAILSLOT_TOKEN ELF_MCP_TOKEN"

mkdir -p "$GUIDE_OUT_DIR"
rm -f "$GUIDE_OUT_DIR/exit-code"
umask 077
ENVFILE="$(mktemp "${TMPDIR:-/tmp}/guide-env.XXXXXX")"
for v in $VARS; do printf 'export %s=%q\n' "$v" "${!v-}" >> "$ENVFILE"; done

CMD="$(mktemp "${TMPDIR:-/tmp}/run-guide.XXXXXX")"
mv "$CMD" "$CMD.command"; CMD="$CMD.command"
cat > "$CMD" <<CMDEOF
#!/bin/bash
cd "$WS" || exit 1
. "$ENVFILE"; rm -f "$ENVFILE"
printf '\\e[3;0;25t\\e[8;48;170t'  # move to top-left and resize (xterm sequences; no Automation permission)
clear
echo "=== Elf guide: \$GUIDE ==="
echo
STATE="\$(mktemp -d)"
flush() {
  for f in "\$GUIDE_OUT_DIR"/logs/*; do
    [ -f "\$f" ] || continue
    k="\$STATE/\$(basename "\$f")"; off=\$(cat "\$k" 2>/dev/null || echo 0); size=\$(wc -c < "\$f" | tr -d ' ')
    if [ "\$size" -gt "\$off" ]; then
      [ "\$off" -eq 0 ] && printf '\n--- %s ---\n' "\$(basename "\$f" | sed 's/^step-//')"
      tail -c +\$((off + 1)) "\$f"; echo "\$size" > "\$k"
    fi
  done
}
bash "runners/\$GUIDE.sh" > "\$GUIDE_OUT_DIR/runner.out" 2>&1 &
PID=\$!
while kill -0 \$PID 2>/dev/null; do flush; sleep 1; done
wait \$PID; RC=\$?
flush
echo; echo "=== \$GUIDE finished: exit \$RC ==="
sleep 5
echo \$RC > "\$GUIDE_OUT_DIR/exit-code"
CMDEOF
chmod 700 "$CMD"

# `open` brings Terminal to the front; no osascript, which would trigger an Automation
# permission prompt that covers the recording and blocks for ~2 minutes.
open -a Terminal "$CMD"

# Bounded wait; the job timeout (30m) is the outer limit.
for _ in $(seq 1 1700); do
  [ -f "$GUIDE_OUT_DIR/exit-code" ] && break
  sleep 1
done
rm -f "$ENVFILE" "$CMD"
[ -f "$GUIDE_OUT_DIR/exit-code" ] || { echo "guide timed out waiting for Terminal run"; exit 124; }
RC="$(cat "$GUIDE_OUT_DIR/exit-code")"
echo "guide exit code: $RC"
exit "$RC"
