// usage: swift set-wallpaper.swift <image file>   (sets it on every screen)
import AppKit
let url = URL(fileURLWithPath: CommandLine.arguments[1])
for screen in NSScreen.screens {
  try NSWorkspace.shared.setDesktopImageURL(url, for: screen, options: [.allowClipping: true])
}
