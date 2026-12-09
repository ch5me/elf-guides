# Elf Guides

Executable, recorded how-to guides for [Elf](https://elf.dance) and the agent tools it works with:
installing Elf, setting up Claude Code, Gemini, Codex and Cursor, and connecting MCP servers.

Each guide is a test. A YAML workflow in [`guides/`](guides/) lists the steps, the command
each step runs, and a check that proves the step worked. CI runs every guide on a clean
GitHub-hosted macOS runner, screen-records the run, and publishes the video, per-step
screenshots and a pass/fail report as build artifacts. If a check fails, the guide is out
of date and the build goes red.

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

## Run a guide

From the Actions tab, run **Record guides** and pick a guide (or `all`), or run one locally on a
disposable Mac or VM:

```bash
GUIDE_OUT_DIR=./out bash runners/elf-mac-app-install.sh
```

Guides change the machine they run on (they install apps). Do not run them on a Mac you care about.

## License

MIT
