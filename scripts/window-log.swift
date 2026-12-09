// Log on-screen window geometry while a guide records, so a later privacy pass can tie each
// masked region to the window it belongs to (and stop masking where another window covers it).
// Usage: window-log <out.jsonl>. Writes one line per change:
//   {"t": <epoch ms>, "scale": <pixels per point>, "windows": [front to back: {id, owner, layer, x, y, w, h}]}
// No window titles are recorded.
import CoreGraphics
import Foundation

let path = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "windows.jsonl"
FileManager.default.createFile(atPath: path, contents: nil)
guard let out = FileHandle(forWritingAtPath: path) else { exit(1) }
let display = CGMainDisplayID()
let scale = Double(CGDisplayPixelsWide(display)) / max(1, Double(CGDisplayBounds(display).width))
var last = ""
while true {
    let info = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] ?? []
    var rows: [String] = []
    for w in info {
        guard let b = w[kCGWindowBounds as String] as? [String: Any],
              let x = b["X"] as? Double, let y = b["Y"] as? Double,
              let width = b["Width"] as? Double, let height = b["Height"] as? Double,
              (w[kCGWindowAlpha as String] as? Double ?? 1) > 0.05, width >= 8, height >= 8 else { continue }
        let owner = (w[kCGWindowOwnerName as String] as? String ?? "")
            .replacingOccurrences(of: "\\", with: "").replacingOccurrences(of: "\"", with: "")
        rows.append("{\"id\":\(w[kCGWindowNumber as String] as? Int ?? 0),\"owner\":\"\(owner)\",\"layer\":\(w[kCGWindowLayer as String] as? Int ?? 0),\"x\":\(Int(x)),\"y\":\(Int(y)),\"w\":\(Int(width)),\"h\":\(Int(height))}")
    }
    let body = rows.joined(separator: ",")
    if body != last {
        last = body
        let ms = Int(Date().timeIntervalSince1970 * 1000)
        out.write("{\"t\":\(ms),\"scale\":\(scale),\"windows\":[\(body)]}\n".data(using: .utf8)!)
    }
    usleep(100_000)
}
