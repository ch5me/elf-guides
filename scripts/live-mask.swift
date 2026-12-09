// Live privacy masks drawn by macOS itself while a guide records.
// Reads on-screen text through Accessibility, and for each sensitive element puts a black,
// click-through window directly above the window that owns it. Because the mask is a real
// window in the window stack, the system occludes it exactly like the text underneath: another
// window in front covers the mask too, so a bar never sits on the wrong window.
// Sensitive = any text containing a line of <hide file>, any email address, a text field holding
// the start of a hide line (so typing is covered), or a text field holding a 6-digit code.
// Detection lags the screen by a fraction of a second, so the after-the-fact video pass stays on.
// usage: live-mask <hide file: one text per line> <log file>   (needs Accessibility permission)
import AppKit
import ApplicationServices

@_silgen_name("_AXUIElementGetWindow")
func _AXUIElementGetWindow(_ element: AXUIElement, _ id: UnsafeMutablePointer<CGWindowID>) -> AXError

let hideFile = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : ""
let logPath = CommandLine.arguments.count > 2 ? CommandLine.arguments[2] : "/dev/null"
let hides = ((try? String(contentsOfFile: hideFile, encoding: .utf8)) ?? "")
  .split(separator: "\n").map { $0.trimmingCharacters(in: .whitespaces).lowercased() }.filter { $0.count >= 3 }
let email = try! NSRegularExpression(pattern: "[A-Z0-9._%+-]+@[A-Z0-9.-]+\\.[A-Z]{2,}", options: .caseInsensitive)
let code = try! NSRegularExpression(pattern: "^\\s*\\d{6}\\s*$")

func log(_ line: String) {
  if !FileManager.default.fileExists(atPath: logPath) { FileManager.default.createFile(atPath: logPath, contents: nil) }
  if let h = FileHandle(forWritingAtPath: logPath) { h.seekToEndOfFile(); h.write((line + "\n").data(using: .utf8)!); h.closeFile() }
}

func sensitive(_ text: String, field: Bool) -> Bool {
  let t = text.lowercased()
  let all = NSRange(t.startIndex..., in: t)
  if hides.contains(where: { t.contains($0) }) || email.firstMatch(in: t, range: all) != nil { return true }
  guard field else { return false }
  let typed = t.trimmingCharacters(in: .whitespaces)
  return code.firstMatch(in: t, range: all) != nil || (typed.count >= 3 && hides.contains { $0.hasPrefix(typed) })
}

func attr<T>(_ e: AXUIElement, _ name: String) -> T? {
  var value: CFTypeRef?
  return AXUIElementCopyAttributeValue(e, name as CFString, &value) == .success ? value as? T : nil
}

func frame(_ e: AXUIElement) -> CGRect? {
  var p: CFTypeRef?, s: CFTypeRef?
  guard AXUIElementCopyAttributeValue(e, kAXPositionAttribute as CFString, &p) == .success,
        AXUIElementCopyAttributeValue(e, kAXSizeAttribute as CFString, &s) == .success else { return nil }
  var point = CGPoint.zero, size = CGSize.zero
  AXValueGetValue(p as! AXValue, .cgPoint, &point)
  AXValueGetValue(s as! AXValue, .cgSize, &size)
  return CGRect(origin: point, size: size)
}

struct Hit: Hashable { let window: CGWindowID; let x, y, w, h: Int }

/// Walk one window's accessibility tree and collect the frames of sensitive text.
func scan(_ root: AXUIElement, window: CGWindowID, budget: inout Int, into hits: inout Set<Hit>, depth: Int = 0) {
  if budget <= 0 || depth > 60 { return }
  budget -= 1
  let role: String = attr(root, kAXRoleAttribute) ?? ""
  let field = role == "AXTextField" || role == "AXTextArea" || role == "AXComboBox"
  if field || role == "AXStaticText" || role == "AXLink" || role == "AXHeading" {
    let text: String = attr(root, kAXValueAttribute) ?? attr(root, kAXTitleAttribute) ?? ""
    // A whole terminal or document is one huge text area: too coarse to mask live.
    if !text.isEmpty, text.count <= 300, sensitive(text, field: field), let f = frame(root), f.width >= 4, f.height >= 4, f.height <= 120 {
      hits.insert(Hit(window: window, x: Int(f.minX) - 3, y: Int(f.minY) - 3, w: Int(f.width) + 6, h: Int(f.height) + 6))
    }
  }
  let children: [AXUIElement] = attr(root, kAXChildrenAttribute) ?? []
  for child in children { scan(child, window: window, budget: &budget, into: &hits, depth: depth + 1) }
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let me = ProcessInfo.processInfo.processIdentifier
var masks: [Hit: NSWindow] = [:]
var prepared = Set<pid_t>()
var lastCount = -1
log("started trusted=\(AXIsProcessTrusted()) hides=\(hides.count)")

func tick() {
  let info = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] ?? []
  var pids: [pid_t] = []
  for w in info where (w[kCGWindowLayer as String] as? Int ?? 1) == 0 {
    let pid = pid_t(w[kCGWindowOwnerPID as String] as? Int ?? 0)
    if pid != me, pid != 0, !pids.contains(pid) { pids.append(pid) }
  }
  var hits = Set<Hit>()
  for pid in pids {
    let element = AXUIElementCreateApplication(pid)
    if prepared.insert(pid).inserted {
      AXUIElementSetMessagingTimeout(element, 0.3)
      // Electron and Chromium apps only publish their tree once asked.
      AXUIElementSetAttributeValue(element, "AXManualAccessibility" as CFString, kCFBooleanTrue)
    }
    let windows: [AXUIElement] = attr(element, kAXWindowsAttribute) ?? []
    for window in windows {
      var id: CGWindowID = 0
      guard _AXUIElementGetWindow(window, &id) == .success, id != 0 else { continue }
      var budget = 5000
      scan(window, window: id, budget: &budget, into: &hits)
    }
  }
  let screenHeight = NSScreen.screens.first?.frame.height ?? 0
  for (hit, window) in masks where !hits.contains(hit) { window.orderOut(nil); masks[hit] = nil }
  for hit in hits {
    let window = masks[hit] ?? {
      let w = NSWindow(contentRect: .zero, styleMask: .borderless, backing: .buffered, defer: false)
      w.backgroundColor = .black; w.isOpaque = true; w.hasShadow = false
      w.ignoresMouseEvents = true; w.isReleasedWhenClosed = false
      w.collectionBehavior = [.transient, .ignoresCycle, .fullScreenAuxiliary]
      masks[hit] = w
      return w
    }()
    window.setFrame(NSRect(x: hit.x, y: Int(screenHeight) - hit.y - hit.h, width: hit.w, height: hit.h), display: true)
    // Directly above its own window, re-asserted every tick in case that window was raised.
    window.order(.above, relativeTo: Int(hit.window))
  }
  if hits.count != lastCount { lastCount = hits.count; log("\(Int(Date().timeIntervalSince1970 * 1000)) masks=\(hits.count)") }
}

Timer.scheduledTimer(withTimeInterval: 0.15, repeats: true) { _ in tick() }
app.run()
