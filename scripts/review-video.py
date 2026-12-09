#!/usr/bin/env python3
"""Break a recording into contact sheets and, optionally, have an AI judge look at them.

Usage: review-video.py <demo.mp4> [--out DIR] [--every SECONDS] [--judge-cmd CMD]

Writes DIR/sheet-NN.jpg (3x3 frames, one frame every --every seconds, time stamped) and
DIR/review.json. DIR defaults to <video dir>/review.

Content addressed: review.json records the sha256 of the video and of the judge inputs.
Re-running on the same video does nothing; changing only the judge re-runs only the judge.

The judge is any command (--judge-cmd or $REVIEW_JUDGE_CMD). It is run as
`CMD <rubric file> <sheet>...` and must print one JSON object:
  {"verdict": "pass" | "warn" | "fail", "issues": ["..."]}
No judge configured means sheets only.
"""
import argparse
import glob
import hashlib
import json
import os
import re
import shlex
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ap = argparse.ArgumentParser()
ap.add_argument("video")
ap.add_argument("--out")
ap.add_argument("--every", type=float, default=5)
ap.add_argument("--judge-cmd", default=os.environ.get("REVIEW_JUDGE_CMD", ""))
ap.add_argument("--rubric", default=os.path.join(HERE, "review-rubric.md"))
a = ap.parse_args()
out = a.out or os.path.join(os.path.dirname(os.path.abspath(a.video)), "review")
os.makedirs(out, exist_ok=True)
state_path = os.path.join(out, "review.json")


def sha(*parts):
    h = hashlib.sha256()
    for p in parts:
        h.update(open(p, "rb").read() if os.path.isfile(p) else str(p).encode())
    return h.hexdigest()


try:
    state = json.load(open(state_path))
except (OSError, ValueError):
    state = {}

sheets_key = sha(a.video, a.every)
if state.get("sheetsKey") != sheets_key or not glob.glob(os.path.join(out, "sheet-*.jpg")):
    for old in glob.glob(os.path.join(out, "sheet-*.jpg")):
        os.remove(old)
    stamp = r"drawtext=text='%{pts\:hms}':x=8:y=8:fontsize=20:fontcolor=white:box=1:boxcolor=black@0.6"
    vf = f"fps=1/{a.every},scale=640:-2,{stamp},tile=3x3:padding=4:margin=4"
    r = subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", a.video, "-vf", vf, "-q:v", "4",
                        os.path.join(out, "sheet-%02d.jpg")], capture_output=True, text=True)
    if r.returncode:  # ffmpeg builds without drawtext: same sheets, no time stamps
        vf = vf.replace(stamp + ",", "")
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", a.video, "-vf", vf, "-q:v", "4",
                        os.path.join(out, "sheet-%02d.jpg")], check=True)
    state = {"sheetsKey": sheets_key, "video": os.path.basename(a.video), "everySeconds": a.every}
sheets = sorted(glob.glob(os.path.join(out, "sheet-*.jpg")))
state["sheets"] = [os.path.basename(s) for s in sheets]

if a.judge_cmd:
    judge_key = sha(sheets_key, a.judge_cmd, a.rubric)
    if state.get("judgeKey") != judge_key:
        r = subprocess.run([*shlex.split(a.judge_cmd), a.rubric, *sheets], capture_output=True, text=True)
        m = re.search(r"\{.*\}", r.stdout, re.S)
        try:
            verdict = json.loads(m.group(0)) if m else None
        except ValueError:
            verdict = None
        if not verdict or verdict.get("verdict") not in ("pass", "warn", "fail"):
            verdict = {"verdict": "warn", "issues": ["judge gave no usable answer: " + (r.stderr or r.stdout)[-300:]]}
        state.update(judgeKey=judge_key, judge=verdict)

json.dump(state, open(state_path, "w"), indent=2)
print(json.dumps({"sheets": len(sheets), "judge": state.get("judge")}))
sys.exit(1 if state.get("judge", {}).get("verdict") == "fail" else 0)
