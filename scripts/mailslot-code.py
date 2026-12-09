"""Wait for the newest 6-digit Elf sign-in code sent to an inbox after a given time.

Usage: python3 scripts/mailslot-code.py <email> <since-epoch-ms> [timeout-seconds]
Reads MAILSLOT_TOKEN from the environment. Prints only the code.
"""
import json
import os
import re
import sys
import time
import urllib.parse
import subprocess

BASE = "https://mailslot-elf-dance.hassoncs.workers.dev/v1/inboxes"


def get(url, token):
    # curl, not urllib: when guides run inside Terminal on macOS 15, Python's own network
    # access triggers a "find devices on local networks" prompt and the request stalls.
    out = subprocess.run(
        ["curl", "-fsS", "-m", "15", "-A", "elf-guides-ci", "-H", f"Authorization: Bearer {token}", url],
        capture_output=True, text=True)
    if out.returncode != 0:
        raise RuntimeError(f"curl exit {out.returncode}")
    return json.loads(out.stdout)


def main():
    email, since = sys.argv[1], int(sys.argv[2])
    timeout = int(sys.argv[3]) if len(sys.argv) > 3 else 120
    token = os.environ["MAILSLOT_TOKEN"]
    inbox = f"{BASE}/{urllib.parse.quote(email, safe='')}/messages"
    deadline = time.time() + timeout
    while time.time() < deadline:
        try:
            messages = get(inbox, token).get("messages", [])
        except Exception as exc:  # network blips: keep polling
            print(f"mailslot: {type(exc).__name__}", file=sys.stderr)
            messages = []
        fresh = sorted(
            (m for m in messages
             if "your elf code" in (m.get("subject") or "").lower() and m.get("receivedAt", 0) >= since),
            key=lambda m: m["receivedAt"],
            reverse=True,
        )
        if fresh:
            detail = get(f"{inbox}/{fresh[0]['id']}", token)
            match = re.search(r"code is (\d{6})\b", (detail.get("message") or {}).get("text") or "")
            if match:
                print(match.group(1))
                return
        time.sleep(3)
    sys.exit("mailslot: no sign-in code arrived")


if __name__ == "__main__":
    main()
