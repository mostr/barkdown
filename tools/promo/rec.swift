import AppKit
import AVFoundation
import ScreenCaptureKit
// rec <script> <outdir> [record]
let a = CommandLine.arguments, script = a[1], out = a[2], recording = a.count > 3
let base = ProcessInfo.processInfo.environment["PROMO_DIR"]!, home = base + "/home", bin = base + "/app/Barkdown"
_ = NSApplication.shared
setbuf(stdout, nil)
func hash(_ s: String) -> UInt64 { var h: UInt64 = 5381; for b in s.utf8 { h = (h * 33 + UInt64(b)) % 1_000_000_007 }; return h }
let prefKey = "local.barkdown.\(hash(home + "/.config/barkdown/config"))"
let prefs = UserDefaults(suiteName: "local.barkdown.window")!
prefs.set("64 40 1920 1200 0 0 2048 1285 ", forKey: prefKey); prefs.synchronize()
var env = ProcessInfo.processInfo.environment; env["HOME"] = home; env["XDG_CONFIG_HOME"] = nil
func launch(_ files: [String]) -> Process { let p = Process(); p.executableURL = URL(fileURLWithPath: bin); p.arguments = files; p.environment = env; p.currentDirectoryURL = URL(fileURLWithPath: home + "/Notes"); p.standardInput = FileHandle.nullDevice; p.standardOutput = FileHandle.nullDevice; p.standardError = FileHandle.nullDevice; try! p.run(); return p }
func idle() -> Double { CGEventSource.secondsSinceLastEventType(.hidSystemState, eventType: CGEventType(rawValue: ~0)!) }
func nap(_ s: Double) { RunLoop.current.run(until: Date(timeIntervalSinceNow: s)) }
let home0 = NSEvent.mouseLocation, H = NSScreen.screens[0].frame.height
let app = launch([]); let pid = app.processIdentifier
var writer: Writer?
func stop(_ why: String, _ code: Int32) -> Never {
    writer?.finish()
    app.terminate(); app.waitUntilExit()
    prefs.removeObject(forKey: prefKey); prefs.synchronize()
    CGWarpMouseCursorPosition(CGPoint(x: home0.x, y: H - home0.y))
    print(why); exit(code)
}
func window() -> (UInt32, CGRect)? {
    for w in CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID) as! [[String: Any]] where (w[kCGWindowOwnerPID as String] as! Int32) == pid && (w[kCGWindowLayer as String] as! Int) == 0 {
        var r = CGRect.zero; CGRectMakeWithDictionaryRepresentation(w[kCGWindowBounds as String] as! CFDictionary, &r)
        if r.width > 300 { return (w[kCGWindowNumber as String] as! UInt32, r) }
    }
    return nil
}
for _ in 0..<60 { nap(0.1); if window() != nil { break } }
nap(1.2)
guard let (id, R) = window() else { stop("no window", 2) }
print("window \(R)"); if R.width != 1920 || R.height != 1200 { stop("window is not 1920x1200", 10) }
NSRunningApplication(processIdentifier: pid)?.activate(); nap(0.6)
var last = Date()
func check() {
    if idle() < Date().timeIntervalSince(last) - 0.5 { stop("someone is using the Mac", 4) }
    if NSWorkspace.shared.frontmostApplication?.processIdentifier != pid { stop("not frontmost", 3) }
}
let canvas = CGColor(srgbRed: 14/255, green: 14/255, blue: 16/255, alpha: 1)
final class Writer: NSObject, SCStreamOutput {
    let w: AVAssetWriter, i: AVAssetWriterInput, q = DispatchQueue(label: "frames"); var stream: SCStream!; var first: CMTime?; var lastBuf: CMSampleBuffer?; var n = 0
    init(_ win: SCWindow) {
        w = try! AVAssetWriter(url: URL(fileURLWithPath: out + "/raw.mov"), fileType: .mov)
        i = AVAssetWriterInput(mediaType: .video, outputSettings: [AVVideoCodecKey: AVVideoCodecType.hevc, AVVideoWidthKey: 1920, AVVideoHeightKey: 1200, AVVideoCompressionPropertiesKey: [AVVideoAverageBitRateKey: 60_000_000]])
        i.expectsMediaDataInRealTime = true; w.add(i); super.init()
        let c = SCStreamConfiguration(); c.width = 1920; c.height = 1200; c.minimumFrameInterval = CMTime(value: 1, timescale: 60); c.showsCursor = false; c.ignoreShadowsSingleWindow = true; c.queueDepth = 8
        c.backgroundColor = canvas; c.colorSpaceName = CGColorSpace.sRGB
        stream = SCStream(filter: SCContentFilter(desktopIndependentWindow: win), configuration: c, delegate: nil)
        try! stream.addStreamOutput(self, type: .screen, sampleHandlerQueue: q)
    }
    func stream(_ s: SCStream, didOutputSampleBuffer b: CMSampleBuffer, of t: SCStreamOutputType) {
        guard let at = (CMSampleBufferGetSampleAttachmentsArray(b, createIfNecessary: false) as? [[SCStreamFrameInfo: Any]])?.first, let st = at[.status] as? Int, st == SCFrameStatus.complete.rawValue else { return }
        if first == nil { first = b.presentationTimeStamp; w.startWriting(); w.startSession(atSourceTime: first!) }
        if i.isReadyForMoreMediaData { i.append(b); lastBuf = b; n += 1 }
    }
    func now() -> Double { first == nil ? 0 : CMTimeGetSeconds(CMClockGetTime(CMClockGetHostTimeClock())) - CMTimeGetSeconds(first!) }
    func finish() {
        var done = false; let end = CMClockGetTime(CMClockGetHostTimeClock())
        Task { try? await stream.stopCapture(); self.w.endSession(atSourceTime: end); self.i.markAsFinished(); await self.w.finishWriting(); done = true }
        while !done { nap(0.05) }; print("frames \(n)")
    }
}
if recording {
    try? FileManager.default.removeItem(atPath: out + "/raw.mov")
    var ready = false
    var failed = ""
    Task { do { let c = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: true)
        guard let win = c.windows.first(where: { $0.windowID == id }) else { failed = "window not listed"; return }
        let w = Writer(win); try await w.stream.startCapture(); writer = w; ready = true } catch { failed = "\(error)" } }
    var waited = 0; while !ready || writer?.first == nil { nap(0.02); waited += 1; if !failed.isEmpty { stop("capture: \(failed)", 8) }; if waited > 500 { stop("no frames", 9) } }
}
let codes: [String: UInt16] = ["a":0,"s":1,"f":3,"z":6,"x":7,"c":8,"v":9,"b":11,"w":13,"e":14,"r":15,"1":18,"=":24,"-":27,"0":29,"p":35,"i":34,"l":37,"n":45,"enter":36,"tab":48,"space":49,"back":51,"esc":53,"left":123,"right":124,"down":125,"up":126,"home":115,"end":119,"pagedown":121,"pageup":116]
func key(_ s: String) {
    check(); var f: CGEventFlags = []; let ps = s.split(separator: "+").map(String.init)
    for m in ps.dropLast() { f.insert(["cmd": .maskCommand, "shift": .maskShift, "opt": .maskAlternate, "ctrl": .maskControl][m]!) }
    for d in [true, false] { let e = CGEvent(keyboardEventSource: nil, virtualKey: codes[ps.last!]!, keyDown: d)!; e.flags = f; e.postToPid(pid); last = Date() }
    nap(0.05)
}
func type(_ s: String, _ pace: Double) { for c in s { check(); let u = Array(String(c).utf16); for d in [true, false] { let e = CGEvent(keyboardEventSource: nil, virtualKey: 0, keyDown: d)!; e.flags = []; e.keyboardSetUnicodeString(stringLength: u.count, unicodeString: u); e.postToPid(pid); last = Date() }; nap(pace * Double.random(in: 0.7...1.4)) } }
let Z = 1920.0 / 1120.0
var P = CGPoint(x: R.midX, y: R.midY + 40)
func mouse(_ t: CGEventType, _ p: CGPoint, _ n: Int64 = 1) { check(); guard R.contains(p) else { stop("outside the window", 6) }; let e = CGEvent(mouseEventSource: nil, mouseType: t, mouseCursorPosition: p, mouseButton: .left)!; e.setIntegerValueField(.mouseEventClickState, value: n); e.post(tap: .cghidEventTap); last = Date(); P = p }
func glide(_ x: Double, _ y: Double, _ t: CGEventType = .mouseMoved, _ secs: Double = 0.55) { let s = P, g = CGPoint(x: R.minX + x * Z, y: R.minY + y * Z), n = Int(secs * 60); for k in 1...n { let u = Double(k) / Double(n), v = u * u * (3 - 2 * u); mouse(t, CGPoint(x: s.x + (g.x - s.x) * v, y: s.y + (g.y - s.y) * v)); nap(secs / Double(n) * 0.8) } }
func click(_ n: Int64) { for k in 1...n { mouse(.leftMouseDown, P, k); nap(0.05); mouse(.leftMouseUp, P, k); nap(0.06) } }
mouse(.mouseMoved, P)
var trail: [[Double]] = []
let arrow = NSCursor.arrow.hotSpot
let tick = Timer(timeInterval: 1.0 / 60, repeats: true) { _ in
    guard let w = writer else { return }
    let h = NSCursor.currentSystem?.hotSpot ?? arrow
    trail.append([w.now(), P.x - R.minX, P.y - R.minY, h == arrow ? 0 : 1])
}
RunLoop.current.add(tick, forMode: .common)
var log: [[String: Any]] = []
for line in try! String(contentsOfFile: script, encoding: .utf8).split(separator: "\n").map(String.init) where !line.hasPrefix("#") && !line.isEmpty {
    let i = line.firstIndex(of: " ") ?? line.endIndex, op = String(line[..<i]), rest = i < line.endIndex ? String(line[line.index(after: i)...]) : ""
    let f = rest.split(separator: " ").compactMap { Double($0) }
    switch op {
    case "cap": log.append(["at": writer?.now() ?? 0, "id": rest]); print("\(String(format: "%.2f", writer?.now() ?? 0)) \(rest)")
    case "type": type(rest, 0.045)
    case "fast": type(rest, 0.022)
    case "key": key(rest)
    case "keys": let w = rest.split(separator: " "); for _ in 0..<Int(w[1])! { key(String(w[0])); nap(Double(w[2])!) }
    case "wait": nap(recording ? f[0] : min(f[0], 0.5))
    case "move": glide(f[0], f[1])
    case "click": glide(f[0], f[1]); nap(0.12); click(1)
    case "double": glide(f[0], f[1]); nap(0.12); click(2)
    case "drag": glide(f[0], f[1]); nap(0.15); mouse(.leftMouseDown, P); nap(0.1); glide(f[2], f[3], .leftMouseDragged, f.count > 4 ? f[4] : 0.9); nap(0.1); mouse(.leftMouseUp, P)
    case "wheel": for _ in 0..<Int(f[0]) { check(); let e = CGEvent(scrollWheelEvent2Source: nil, units: .pixel, wheelCount: 1, wheel1: Int32(f[1]), wheel2: 0, wheel3: 0)!; e.post(tap: .cghidEventTap); last = Date(); nap(0.016) }
    case "open": let p = launch(rest.split(separator: " ").map(String.init)); p.waitUntilExit(); print("handed over, exit \(p.terminationStatus)")
    case "append": let w = rest.split(separator: "|"); let path = home + "/Notes/" + w[0]; try! (String(contentsOfFile: path, encoding: .utf8) + w[1].replacingOccurrences(of: "\\n", with: "\n")).write(toFile: path, atomically: true, encoding: .utf8)
    case "shot": if !recording { nap(0.5); let s = Process(); s.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture"); s.arguments = ["-x", "-o", "-l\(id)", "\(out)/\(rest).png"]; try! s.run(); s.waitUntilExit() }
    default: stop("unknown \(op)", 7)
    }
}
tick.invalidate()
if recording { try! JSONSerialization.data(withJSONObject: trail).write(to: URL(fileURLWithPath: out + "/trail.json")); try! JSONSerialization.data(withJSONObject: log).write(to: URL(fileURLWithPath: out + "/caps.json")) }
stop("done", 0)
