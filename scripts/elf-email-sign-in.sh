#!/usr/bin/env bash
# Sign the Elf desktop app in with an email code, the way a person would:
# Elf "Continue with email" -> type email -> browser "Send sign-in code" -> type code from inbox.
# Needs ELF_TEST_EMAIL and MAILSLOT_TOKEN (a test account and its inbox token, never a real user).
set -euo pipefail
cd "$(dirname "$0")/.."
: "${ELF_TEST_EMAIL:?ELF_TEST_EMAIL is required}"
: "${MAILSLOT_TOKEN:?MAILSLOT_TOKEN is required}"
AX="osascript -l JavaScript scripts/ax.js"

$AX press Elf "Continue with email" 180
$AX type Elf "Email" "$ELF_TEST_EMAIL" 30
osascript -e 'tell application "System Events" to key code 36' # Return submits the email form

# Elf opens the sign-in page in the default browser with the email filled in.
SINCE_MS=$(python3 -c 'import time; print(int(time.time()*1000))')
$AX press Safari "Send sign-in code" 90
CODE=$(python3 scripts/mailslot-code.py "$ELF_TEST_EMAIL" "$SINCE_MS" 150)
[ -n "${GITHUB_ACTIONS:-}" ] && echo "::add-mask::$CODE"
$AX type Safari "Sign-in code" "$CODE" 30
$AX press Safari "Sign in with code" 30

# The page redirects back to Elf, which stores the account.
DATA="$HOME/Library/Application Support/Elf"
for _ in $(seq 1 45); do
  [ -s "$DATA/elf-account.bin" ] && { echo "signed in"; exit 0; }
  sleep 2
done
echo "elf-email-sign-in: Elf did not store an account" >&2
exit 1
