#!/usr/bin/env python3
"""Write a guide run as a replayable trace (ch5.hands-trace.v1).

Usage: hands-trace.py <out dir of a guide run> <guides/slug.yaml> <trace run id> [dest root]
Writes <dest root>/<run id>/{meta.json,trace.jsonl,frames/}; dest root defaults to <out dir>/trace.
Safe to re-run while the guide is still going: it rewrites the trace from step-results.json.
"""
import json
import os
import re
import shutil
import sys
from datetime import datetime, timedelta, timezone

out, guide, run_id = sys.argv[1:4]
dest = os.path.join(sys.argv[4] if len(sys.argv) > 4 else os.path.join(out, "trace"), run_id)
results_path = os.path.join(out, "step-results.json")
results = json.load(open(results_path)) if os.path.exists(results_path) else []
slug = os.path.splitext(os.path.basename(guide))[0]

titles, step = {}, None
for line in open(guide):
    m = re.match(r"\s+id:\s*(\S+)", line)
    if m:
        step = m.group(1).strip("\"'")
    m = re.match(r"\s+title:\s*(.+?)\s*$", line)
    if m and step:
        titles.setdefault(step, m.group(1).strip("\"'"))

iso = lambda t: t.strftime("%Y-%m-%dT%H:%M:%S.%f")[:-3] + "Z"
total = sum(s.get("durationMs") or 0 for s in results)
end = datetime.fromtimestamp(os.path.getmtime(results_path if results else out), timezone.utc)
clock = end - timedelta(milliseconds=total)
base = {"schema": "ch5.hands-trace.v1", "runId": run_id, "sessionId": None,
        "surface": "desktop", "source": "elf-hands", "command": "guide", "subcommand": slug,
        "system1": False, "args": [], "redactedFieldCount": 0, "retryCount": 0}

os.makedirs(os.path.join(dest, "frames"), exist_ok=True)
lines = []
for seq, s in enumerate(results, 1):
    sid, ms = s["stepId"], s.get("durationMs") or 0
    failed = not (s.get("passed") or s.get("skipped"))
    entry = {**base, "seq": seq, "ts": iso(clock), "nodeId": sid, "action": sid,
             "label": titles.get(sid, sid) + (" (skipped)" if s.get("skipped") else ""),
             "durationMs": ms, "phases": {"executeMs": ms}, "ok": not failed,
             "errorCode": "check_failed" if failed else None}
    shot = os.path.join(out, "screenshots", sid + ".png")
    if os.path.exists(shot):
        shutil.copyfile(shot, os.path.join(dest, "frames", sid + ".png"))
        entry["frame"] = {"relPath": f"frames/{sid}.png", "width": None, "height": None,
                          "masked": False, "privacyMode": "test-account", "localOnly": False}
    lines.append(json.dumps(entry))
    clock += timedelta(milliseconds=ms)

# A system dialog or banner covered the screen: the run is void. Show it as a failed step.
blocked = os.path.join(out, "blocking-dialogs.log")
if os.path.exists(blocked) and os.path.getsize(blocked):
    entry = {**base, "seq": len(lines) + 1, "ts": iso(clock), "nodeId": "blocking-dialog", "action": "judge",
             "label": "Blocking dialog on screen: " + open(blocked).readline().strip(), "durationMs": 0,
             "phases": {}, "ok": False, "errorCode": "blocking_dialog"}
    if os.path.exists(os.path.join(out, "blocking-dialog.png")):
        shutil.copyfile(os.path.join(out, "blocking-dialog.png"), os.path.join(dest, "frames", "blocking-dialog.png"))
        entry["frame"] = {"relPath": "frames/blocking-dialog.png", "width": None, "height": None,
                          "masked": False, "privacyMode": "test-account", "localOnly": False}
    lines.append(json.dumps(entry))

meta = {"schema": "ch5.hands-trace.meta.v1", "runId": run_id, "sessionId": None,
        "surface": "desktop", "source": "elf-hands", "startedAt": iso(end - timedelta(milliseconds=total)),
        "updatedAt": iso(end), "stepCount": len(lines),
        "errorCount": sum(1 for l in lines if '"ok": false' in l), "retryCount": 0,
        "totalDurationMs": total, "lastCommand": f"guide {slug}"}
started = os.path.join(out, "recording-started-at")
if os.path.exists(started):
    meta["recordingStartedAt"] = open(started).read().strip()
open(os.path.join(dest, "trace.jsonl"), "w").write("".join(l + "\n" for l in lines))
json.dump(meta, open(os.path.join(dest, "meta.json"), "w"), indent=2)
print(dest)
