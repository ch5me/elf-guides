You are reviewing contact sheets from a screen recording of a how-to guide for a Mac app.
Each sheet is a 3x3 grid of frames in time order, time stamped in the top-left corner.

Fail the recording if any frame shows:
- a system permission dialog, alert, or notification banner covering the work
- a blank, black or frozen screen for most of the recording
- a secret in plain view (token, password, private key)

Warn (do not fail) for:
- an app's own update prompt, "what's new" sheet or sign-in screen sitting over the work
- windows overlapping so the step being shown is hard to see
- long stretches where nothing changes
- text too small to read

Answer with one JSON object and nothing else:
{"verdict": "pass" | "warn" | "fail", "issues": ["<time stamp>: <what is wrong>"]}
