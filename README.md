# Elf Guides

[![Record guides](https://github.com/ch5me/elf-guides/actions/workflows/record-guides.yml/badge.svg)](https://github.com/ch5me/elf-guides/actions/workflows/record-guides.yml)

**The step-by-step setup guides and videos on [elf.dance/guides](https://elf.dance/guides) come from the workflows in this repo.**
Every guide here is a test: CI runs it for real on a clean GitHub-hosted Mac, records the screen,
and fails if any step stops working. So the video you watch matches the product as it is today.

## Watch the guides

| Guide | Watch | Source |
| --- | --- | --- |
| Install the Elf Mac app | [guide](https://elf.dance/guides/elf-mac-app-install) · [video](https://media.elf.dance/v1/blobs/c02d841e64afa3f91c39c5858b5e1c96044bbfb2a44759341c0804571bbd8274.mp4) | [`guides/elf-mac-app-install.yaml`](guides/elf-mac-app-install.yaml) |
| Claude Code CLI + Elf MCP | [guide](https://elf.dance/guides/claude-code-elf-setup) · [video](https://media.elf.dance/v1/blobs/cb6e93b0e2315a56658955af0cc59e32178f88bf348277ad36858addc6b9e04b.mp4) | [`guides/claude-code-elf-setup.yaml`](guides/claude-code-elf-setup.yaml) |
| Claude for Mac + Elf MCP | [guide](https://elf.dance/guides/claude-desktop-elf-setup) · [video](https://media.elf.dance/v1/blobs/df47aa733d4a13b3ea480ca24b7ee190eee15ae8594bd90964acee8f0600ae61.mp4) | [`guides/claude-desktop-elf-setup.yaml`](guides/claude-desktop-elf-setup.yaml) |
| Codex CLI + Elf MCP | [guide](https://elf.dance/guides/codex-elf-setup) · [video](https://media.elf.dance/v1/blobs/b5ed77b4c5570eb1baf799c84f77422186c1e005b4bd94ac41c709a1f6bb2304.mp4) | [`guides/codex-elf-setup.yaml`](guides/codex-elf-setup.yaml) |
| Cursor + Elf MCP | [guide](https://elf.dance/guides/cursor-elf-setup) · [video](https://media.elf.dance/v1/blobs/e5d5415b7a3565f32d631f72fbc6834b7f4b72cd575f50ef724683cfd5dcf55d.mp4) | [`guides/cursor-elf-setup.yaml`](guides/cursor-elf-setup.yaml) |
| Gemini CLI + Elf MCP | [guide](https://elf.dance/guides/gemini-elf-setup) · [video](https://media.elf.dance/v1/blobs/0c5fc01c07f5dee1988f5378df4c6a9a47836c9556df9d6e3ba77572cd36968e.mp4) | [`guides/gemini-elf-setup.yaml`](guides/gemini-elf-setup.yaml) |
| Grok + Elf MCP | [guide](https://elf.dance/guides/grok-elf-setup) · [video](https://media.elf.dance/v1/blobs/0cfc99ab06d5d05b06b8a46dcd410025c9e1ac35cd9a21066cb3cbdf8b41fee1.mp4) | [`guides/grok-mac-elf-setup.yaml`](guides/grok-mac-elf-setup.yaml) |
| Google Antigravity + Elf MCP | recording now | [`guides/antigravity-elf-setup.yaml`](guides/antigravity-elf-setup.yaml) |
| ChatGPT for Mac + Elf | recording now | [`guides/chatgpt-mac-elf-setup.yaml`](guides/chatgpt-mac-elf-setup.yaml) |
| Codex for Mac + Elf MCP | recording now | [`guides/codex-mac-elf-setup.yaml`](guides/codex-mac-elf-setup.yaml) |
| Muse for Mac + Elf | recording now | [`guides/muse-mac-elf-setup.yaml`](guides/muse-mac-elf-setup.yaml) |

Fresh recordings from every CI run (video, per-step screenshots, pass/fail report) are attached
to the [Record guides runs](https://github.com/ch5me/elf-guides/actions/workflows/record-guides.yml).

## How it works

Each guide is a YAML workflow in [`guides/`](guides/): the steps, the command each step runs,
and a check that proves the step worked. CI runs every guide on a clean GitHub-hosted macOS
runner, screen-records the run, and uploads the video, per-step screenshots and a pass/fail
report as build artifacts. If a check fails, the guide is out of date and the build goes red.

## Layout

- `guides/<slug>.yaml`: the guide (steps, narration, checks)
- `runners/<slug>.sh`: the shell runner generated from the guide; do not edit by hand
- `.github/workflows/record-guides.yml`: runs a guide on macOS and records it

## Add or change a guide

1. Write or edit `guides/<slug>.yaml`.
2. Regenerate its runner with the Elf guide compiler (elf-hands `scripts/elf-guide.mts`):

   ```bash
   bun scripts/elf-guide.mts runner guides/<slug>.yaml \
     --source-label guides/<slug>.yaml --out runners/<slug>.sh
   ```

3. Commit the YAML and the runner together and push to `main`.

The compiler lives in a private repo, so CI cannot regenerate runners; it checks them instead.
Line 3 of every runner is `# source-sha256: <sha256 of the YAML>`. Edit a guide without
regenerating its runner and CI goes red.

## What CI does

`.github/workflows/record-guides.yml` has two jobs:

- **plan** (Ubuntu): runs `scripts/check-runners.py` (fails if any guide lacks a runner or its
  runner is stale), then picks the guides to record. On push that is every guide whose YAML or
  runner changed, or all guides if `scripts/` or the workflow changed. On manual dispatch it is
  the `guide` input (`all` by default).
- **record** (macOS, one matrix job per guide, up to 5 in parallel, failures do not cancel
  the others): runs the guide, screen-records it, and uploads `<slug>-<run id>` with the video,
  screenshots and `step-results.json`.

Check drift locally with `python3 scripts/check-runners.py`.

## Replay a run

Every artifact also holds `trace/<run>/`: `meta.json`, `trace.jsonl` (one line per step, schema
`ch5.hands-trace.v1`) and `frames/`. It is the same format Elf records when an agent drives a browser
or a Mac, so a CI run replays step by step in Elf Studio. `scripts/import-traces.sh <run id>` copies
a finished run's traces into the local trace folder.

## Pinned apps (hermetic installs)

`apps/apps.lock.json` pins every third-party app and CLI the guides install (vendor URL, version, sha256,
size, and for Mac apps the bundle id and codesign Team ID). CH5 mirrors those exact bytes into a private
bucket; `scripts/fetch-app.sh <name> [--install]` downloads from that mirror using this workflow's GitHub
OIDC token (no stored secret), verifies the sha256, and for apps checks `codesign` and the Team ID after
install. If the mirror is down it falls back to the vendor URL, still requiring the locked sha256, and it
fails loudly rather than install an unpinned vendor release. `record-guides.yml` pre-fetches each guide's
pinned artifacts into `$ELF_APPS_CACHE`; a guide opts in by calling `scripts/fetch-app.sh` instead of
`brew install` / `npm install -g`. The mirror itself is private and not part of this repo.

## Run a guide

From the Actions tab, run **Record guides** and pick a guide (or `all`), or run one locally on a
disposable Mac or VM:

```bash
GUIDE_OUT_DIR=./out bash runners/elf-mac-app-install.sh
```

Guides change the machine they run on (they install apps). Do not run them on a Mac you care about.

## License

MIT
