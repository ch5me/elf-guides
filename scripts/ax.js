// Drive an app through the macOS accessibility tree.
// Usage:
//   osascript -l JavaScript scripts/ax.js press <process> <button text> [timeoutSeconds]
//   osascript -l JavaScript scripts/ax.js type  <process> <field label> <text> [timeoutSeconds]
// "type" focuses the first text field whose label contains <field label>, then types <text>
// with real key events so web forms see normal input. Electron apps only expose web content
// once AXManualAccessibility is set on the process, so that is set first.
function run(argv) {
  const [mode, procName, needle, ...rest] = argv;
  const text = mode === "type" ? rest[0] : undefined;
  const timeoutArg = mode === "type" ? rest[1] : rest[0];
  const deadline = Date.now() + Number(timeoutArg || 60) * 1000;
  const se = Application("System Events");
  const proc = se.processes.byName(procName);
  try { proc.attributes.byName("AXManualAccessibility").value = true; } catch (e) {}

  const label = (el) => {
    const parts = [];
    for (const k of ["title", "description", "name", "help"]) {
      try { const v = el[k](); if (v) parts.push(String(v)); } catch (e) {}
    }
    try { const v = el.attributes.byName("AXPlaceholderValue").value(); if (v) parts.push(String(v)); } catch (e) {}
    return parts.join(" | ");
  };
  const roles = mode === "press" ? ["AXButton", "AXLink"] : ["AXTextField"];

  const find = (el, depth) => {
    if (depth > 30) return null;
    let kids = [];
    try { kids = el.uiElements(); } catch (e) { return null; }
    for (const k of kids) {
      let role = "";
      try { role = k.role(); } catch (e) {}
      if (roles.includes(role) && label(k).toLowerCase().includes(needle.toLowerCase())) {
        let enabled = true;
        try { enabled = k.enabled(); } catch (e) {}
        if (enabled) return k;
      }
      const hit = find(k, depth + 1);
      if (hit) return hit;
    }
    return null;
  };

  while (Date.now() < deadline) {
    let windows = [];
    try { windows = proc.windows(); } catch (e) {}
    for (const w of windows) {
      const hit = find(w, 0);
      if (!hit) continue;
      if (mode === "press") {
        hit.actions.byName("AXPress").perform();
        return `pressed: ${needle}`;
      }
      proc.frontmost = true;
      hit.focused = true;
      delay(0.3);
      se.keystroke(text);
      return `typed ${text.length} chars into: ${needle}`;
    }
    delay(2);
  }
  throw new Error(`no enabled ${roles.join("/")} matching "${needle}" in ${procName}`);
}
