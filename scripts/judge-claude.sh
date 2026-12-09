#!/usr/bin/env bash
# Example judge for review-video.py: Claude Code reads the sheets and answers with the verdict JSON.
# usage: judge-claude.sh <rubric file> <sheet>...
set -euo pipefail
rubric="$1"; shift
exec claude -p "$(cat "$rubric")

Read these image files, in order: $*" --allowedTools Read
