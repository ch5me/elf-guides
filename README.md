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

## Run a guide

From the Actions tab, run **Record guides** and pick a guide, or run one locally on a
disposable Mac or VM:

```bash
GUIDE_OUT_DIR=./out bash runners/elf-mac-app-install.sh
```

Guides change the machine they run on (they install apps). Do not run them on a Mac you care about.

## License

MIT
