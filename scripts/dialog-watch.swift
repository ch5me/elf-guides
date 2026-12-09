// Watch for system dialogs and banners that cover the screen during a recording.
// usage: dialog-watch <out dir>
// Appends "<owner> layer=<n> <w>x<h>" to <out dir>/blocking-dialogs.log the first time each
// owner shows a floating window, and lists every floating window seen in window-owners.log.
// Reads window owners only (no screen recording or accessibility permission needed).
import CoreGraphics
import Foundation

let out = CommandLine.arguments[1]
// Always-present system chrome: menu bar, Dock, status items, input menu.
let chrome: Set<String> = ["Window Server", "Dock", "Control Center", "SystemUIServer", "Spotlight", "TextInputMenuAgent"]
var seen = Set<String>(), flagged = Set<String>()

func append(_ file: String, _ line: String) {
  let path = out + "/" + file
  if !FileManager.default.fileExists(atPath: path) { FileManager.default.createFile(atPath: path, contents: nil) }
  if let h = FileHandle(forWritingAtPath: path) { h.seekToEndOfFile(); h.write((line + "\n").data(using: .utf8)!); h.closeFile() }
}

FileManager.default.createFile(atPath: out + "/dialog-watch.ok", contents: nil)
let screen = CGDisplayBounds(CGMainDisplayID())
while true {
  let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID) as? [[String: Any]] ?? []
  for w in list {
    let owner = w[kCGWindowOwnerName as String] as? String ?? "?"
    let layer = w[kCGWindowLayer as String] as? Int ?? 0
    let alpha = w[kCGWindowAlpha as String] as? Double ?? 1
    let b = w[kCGWindowBounds as String] as? [String: Double] ?? [:]
    let (wd, ht) = (b["Width"] ?? 0, b["Height"] ?? 0)
    if layer <= 0 || alpha <= 0 { continue }
    let desc = "\(owner) layer=\(layer) \(Int(wd))x\(Int(ht))"
    if seen.insert(desc).inserted { append("window-owners.log", desc) }
    // A dialog or banner: floating, big enough to read, smaller than the whole screen.
    let dialog = wd >= 200 && ht >= 60 && wd < Double(screen.width) && !chrome.contains(owner)
    if dialog && flagged.insert(owner).inserted { append("blocking-dialogs.log", desc) }
  }
  Thread.sleep(forTimeInterval: 0.5)
}
