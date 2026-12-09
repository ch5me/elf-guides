// Keep the stage tidy while a guide runs:
//  - app windows go to the right of the terminal, so nothing overlaps;
//  - app pop-ups that get in the way (update nags, "what's new", surveys) are declined.
// usage: osascript -l JavaScript scripts/dismiss-popups.js <log file> [seconds to keep watching]
// Each click is appended to the log as "<app>: <button>"; the workflow reports them as warnings.
// Needs Accessibility for the terminal it runs in. Only presses buttons that decline or postpone.
function run(argv) {
  const [logFile, seconds] = argv;
  const decline = /^(not now|later|maybe later|remind me later|no thanks|no, thanks|skip|skip this version)$/i;
  const se = Application("System Events");
  const app = Application.currentApplication(); app.includeStandardAdditions = true;
  ObjC.import("AppKit");
  const screen = $.NSScreen.mainScreen.frame.size;
  // The terminal owns the left 46% of the screen (see mac-setup.sh); apps get the rest.
  const slot = { x: Math.round(screen.width * 0.47), y: 40, w: Math.round(screen.width * 0.52), h: Math.round(screen.height - 130) };
  const place = (w) => {
    try {
      if (w.subrole() !== "AXStandardWindow") return;
      const [x, y] = w.position();
      if (Math.abs(x - slot.x) < 8 && Math.abs(y - slot.y) < 8) return;
      w.position = [slot.x, slot.y];
      w.size = [slot.w, slot.h];
    } catch (e) {}
  };
  const deadline = Date.now() + Number(seconds || 1700) * 1000;
  const press = (el, depth, name) => {
    if (depth > 6) return;
    let kids = [];
    try { kids = el.uiElements(); } catch (e) { return; }
    for (const k of kids) {
      try {
        if (k.role() === "AXButton") {
          const t = String(k.title() || k.description() || "");
          if (decline.test(t.trim())) {
            k.click();
            app.doShellScript("echo " + JSON.stringify(name + ": " + t).replace(/[$`]/g, "") + " >> " + JSON.stringify(logFile));
          }
        }
      } catch (e) {}
      press(k, depth + 1, name);
    }
  };
  while (Date.now() < deadline) {
    let procs = [];
    try { procs = se.processes.whose({ backgroundOnly: false })(); } catch (e) {}
    for (const p of procs) {
      let name = "";
      try { name = p.name(); } catch (e) { continue; }
      if (/^(Terminal|ghostty|Finder)$/i.test(name)) continue;
      try { for (const w of p.windows()) { place(w); press(w, 0, name); } } catch (e) {}
    }
    delay(2);
  }
}
