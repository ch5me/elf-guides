// Press the first button whose title or description contains the given text.
// Usage: osascript -l JavaScript scripts/ax-press.js "<process name>" "<button text>" [timeoutSeconds]
// Electron apps only expose their web content to accessibility after
// AXManualAccessibility is set on the process, so this sets it first.
function run(argv) {
  const [procName, needle, timeoutArg] = argv;
  const deadline = Date.now() + Number(timeoutArg || 60) * 1000;
  const se = Application("System Events");
  const proc = se.processes.byName(procName);
  try { proc.attributes.byName("AXManualAccessibility").value = true; } catch (e) {}

  const label = (el) => {
    const parts = [];
    for (const k of ["title", "description", "name"]) {
      try { const v = el[k](); if (v) parts.push(String(v)); } catch (e) {}
    }
    return parts.join(" | ");
  };

  const find = (el, depth) => {
    if (depth > 30) return null;
    let kids = [];
    try { kids = el.uiElements(); } catch (e) { return null; }
    for (const k of kids) {
      let role = "";
      try { role = k.role(); } catch (e) {}
      if ((role === "AXButton" || role === "AXLink") && label(k).toLowerCase().includes(needle.toLowerCase())) return k;
      const hit = find(k, depth + 1);
      if (hit) return hit;
    }
    return null;
  };

  while (Date.now() < deadline) {
    for (const w of proc.windows()) {
      const hit = find(w, 0);
      if (hit) {
        hit.actions.byName("AXPress").perform();
        return `pressed: ${label(hit)}`;
      }
    }
    delay(2);
  }
  throw new Error(`no button containing "${needle}" in ${procName}`);
}
