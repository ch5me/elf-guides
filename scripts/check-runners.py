#!/usr/bin/env python3
"""Fail if a guide has no committed runner, or its runner was generated from a different YAML.

Runners carry `# source-sha256: <sha256 of guides/<slug>.yaml>` on line 3 (see README).
"""
import hashlib
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
HEADER = re.compile(r"^# source-sha256: ([0-9a-f]{64})\s*$")
problems = []
guides = sorted((ROOT / "guides").glob("*.yaml"))
if not guides:
    problems.append("no guides found under guides/")

for guide in guides:
    slug = guide.stem
    runner = ROOT / "runners" / f"{slug}.sh"
    if not runner.is_file():
        problems.append(f"{slug}: missing runners/{slug}.sh")
        continue
    lines = runner.read_text().splitlines()
    match = HEADER.match(lines[2]) if len(lines) > 2 else None
    if not match:
        problems.append(f"{slug}: runners/{slug}.sh line 3 is not a '# source-sha256: <hex>' header")
        continue
    actual = hashlib.sha256(guide.read_bytes()).hexdigest()
    if match.group(1) != actual:
        problems.append(
            f"{slug}: runners/{slug}.sh is stale (header {match.group(1)[:12]}, guide {actual[:12]})"
        )

for guide in sorted((ROOT / "runners").glob("*.sh")):
    if not (ROOT / "guides" / f"{guide.stem}.yaml").is_file():
        problems.append(f"{guide.stem}: runners/{guide.name} has no guides/{guide.stem}.yaml")

if problems:
    print("Runner drift check FAILED:", file=sys.stderr)
    for p in problems:
        print(f"  - {p}", file=sys.stderr)
    print(
        "Regenerate with: bun <elf-hands>/scripts/elf-guide.mts runner guides/<slug>.yaml "
        "--source-label guides/<slug>.yaml --out runners/<slug>.sh",
        file=sys.stderr,
    )
    sys.exit(1)
print(f"OK: {len(guides)} guide(s) have up-to-date runners")
