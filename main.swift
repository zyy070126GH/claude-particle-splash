import Cocoa
import WebKit
let args = CommandLine.arguments
let appPath = args.count > 1 ? args[1] : "/Applications/Claude.app"
let home = FileManager.default.homeDirectoryForCurrentUser
let dir = home.appendingPathComponent(".claude-splash")
let target = Bundle(path: appPath)?.bundleIdentifier

final class Splash: NSObject, NSApplicationDelegate, WKScriptMessageHandler {
  var win: NSWindow?
  func applicationDidFinishLaunching(_ n: Notification) {
    // 只在进程启动时触发；切回前台不会触发
    NSWorkspace.shared.notificationCenter.addObserver(forName: NSWorkspace.willLaunchApplicationNotification, object: nil, queue: .main) { n in
      let a = n.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
      if a?.bundleIdentifier == target { self.play() }
    }
  }
  func logo() -> String? {  // 只读取图标，不改 Claude.app
    if let d = try? Data(contentsOf: dir.appendingPathComponent("logo.png")) { return d.base64EncodedString() }
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 512, pixelsHigh: 512, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    NSWorkspace.shared.icon(forFile: appPath).draw(in: NSRect(x: 0, y: 0, width: 512, height: 512))
    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])?.base64EncodedString()
  }
  func play() {
    guard win == nil, let screen = NSScreen.screens.first else { return }
    let log = home.appendingPathComponent("Library/Logs/ClaudeSplash.log")
    let old = (try? String(contentsOf: log, encoding: .utf8)) ?? ""
    try? (old + "play \(Date())\n").write(to: log, atomically: true, encoding: .utf8)
    let cfg = WKWebViewConfiguration()
    cfg.userContentController.add(self, name: "done")
    if let b = logo() { cfg.userContentController.addUserScript(WKUserScript(source: "window.LOGO='data:image/png;base64,\(b)'", injectionTime: .atDocumentStart, forMainFrameOnly: true)) }
    let w = NSWindow(contentRect: screen.visibleFrame, styleMask: .borderless, backing: .buffered, defer: false)
    w.level = .statusBar; w.backgroundColor = .black; w.isReleasedWhenClosed = false
    w.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
    let v = WKWebView(frame: NSRect(origin: .zero, size: screen.visibleFrame.size), configuration: cfg)
    v.setValue(false, forKey: "drawsBackground")
    w.isOpaque = false; w.hasShadow = false
    v.loadFileURL(dir.appendingPathComponent("splash.html"), allowingReadAccessTo: dir)
    w.contentView = v; w.orderFrontRegardless(); win = w
    DispatchQueue.main.asyncAfter(deadline: .now() + 20) { if self.win === w { self.dismiss() } }  // 兜底
  }
  func userContentController(_ c: WKUserContentController, didReceive m: WKScriptMessage) {
    if (m.body as? String) == "ready" { win?.backgroundColor = .clear } else { dismiss() }
  }
  func dismiss() {  // 淡出，露出真正的 Claude 主界面
    guard let w = win else { return }
    NSAnimationContext.runAnimationGroup({ c in c.duration = 0.8; w.animator().alphaValue = 0 },
      completionHandler: { w.orderOut(nil); if self.win === w { self.win = nil } })
  }
}
let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let splash = Splash()
app.delegate = splash
app.run()
