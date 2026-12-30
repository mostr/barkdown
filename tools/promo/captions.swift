import AppKit
_ = NSApplication.shared
let fonts = CommandLine.arguments[1], out = CommandLine.arguments[2]
for f in ["IBMPlexMono-Regular", "IBMPlexMono-Bold", "IBMPlexMono-Italic"] { CTFontManagerRegisterFontsForURL(URL(fileURLWithPath: "\(fonts)/\(f).ttf") as CFURL, .process, nil) }
func font(_ b: Bool, _ s: CGFloat) -> NSFont { NSFont(name: b ? "IBMPlexMono-Bold" : "IBMPlexMono", size: s) ?? { fatalError("font") }() }
func c(_ h: Int) -> NSColor { NSColor(srgbRed: CGFloat(h >> 16) / 255, green: CGFloat(h >> 8 & 255) / 255, blue: CGFloat(h & 255) / 255, alpha: 1) }
func text(_ s: String, _ f: NSFont, _ k: NSColor) -> NSAttributedString { NSAttributedString(string: s, attributes: [.font: f, .foregroundColor: k]) }
func save(_ n: String, _ w: Int, _ h: Int, _ bg: NSColor?, _ draw: () -> ()) {
    let r = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: w, pixelsHigh: h, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState(); NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: r); bg?.setFill(); if bg != nil { NSRect(x: 0, y: 0, width: w, height: h).fill() }
    draw(); NSGraphicsContext.restoreGraphicsState(); try! r.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: "\(out)/\(n).png"))
}
let caps: [(String, String, String, [String])] = [
("write", "Markdown renders as you write", "Headings, lists, tasks and quotes take shape while you type.", []),
("source", "Click a block to edit its source", "Everything else stays rendered.", []),
("code", "Code in colour", "Blood, Python, Rust, TypeScript and six more.", ["```", "Tab"]),
("open", "Open files from the terminal", "$ barkdown trip.md packing.md ideas.md", []),
("rich", "Pictures, links, tables, emoji", "GitHub-flavoured Markdown.", []),
("read", "Read, then double-click to write", "Esc goes back to the finished page.", ["⌘E", "Esc"]),
("mermaid", "Mermaid diagrams", "Double-click to edit the source, Esc to draw it.", ["Esc"]),
("long", "Long files stay fast", "All 648 Rust RFCs in one file: 9.4 MB, 1.3 million words.", []),
("search", "Search all open files", "By name, or by what they say.", ["⌘P"]),
("looks", "Dark or light, mono or serif", "Your choice is kept in ~/.config/barkdown/config", ["⇧⌘L", "⇧⌘F"]),
("conflict", "Another program changed the file", "With unsaved edits, you decide which version stays.", []),
]
let W: CGFloat = 2560
for (id, t, s, keys) in caps {
    save(id, 2560, 160, nil) {
        text(t, font(true, 46), c(0xF0F0ED)).draw(at: NSPoint(x: 320, y: 82))
        text(s, font(false, 30), c(0xA6A6A3)).draw(at: NSPoint(x: 320, y: 30))
        var x: CGFloat = 2240
        for k in keys.reversed() {
            let a = NSAttributedString(string: k, attributes: [.font: NSFont.systemFont(ofSize: 38, weight: .medium), .foregroundColor: c(0xF0F0ED)]), z = a.size(), w = z.width + 44
            x -= w; let r = NSRect(x: x, y: 60, width: w, height: 70)
            let p = NSBezierPath(roundedRect: r.insetBy(dx: 1.5, dy: 1.5), xRadius: 14, yRadius: 14); c(0x242427).setFill(); p.fill(); c(0x4A4A4E).setStroke(); p.lineWidth = 3; p.stroke()
            a.draw(at: NSPoint(x: x + 22, y: 60 + (70 - z.height) / 2)); x -= 18
        }
    }
}
let icon = NSImage(contentsOfFile: CommandLine.arguments[3])!
func card(_ n: String, _ lines: [String], _ more: () -> () = {}) {
    save(n, 2560, 1440, c(0x0E0E10)) {
        NSGraphicsContext.current!.imageInterpolation = .high
        icon.draw(in: NSRect(x: (W - 380) / 2, y: 760, width: 380, height: 380))
        let a = text("Barkdown", font(true, 92), c(0xF0F0ED)); a.draw(at: NSPoint(x: (W - a.size().width) / 2, y: 590))
        for (i, l) in lines.enumerated() { let b = text(l, font(false, 40), c(0xA6A6A3)); b.draw(at: NSPoint(x: (W - b.size().width) / 2, y: 500 - CGFloat(i) * 64)) }
        more()
    }
}
card("intro", ["A one-pane Markdown editor for macOS"]) {
    let q = text("Just you and the page.", NSFont(name: "IBMPlexMono-Italic", size: 40)!, c(0xF0F0ED))
    q.draw(at: NSPoint(x: (W - q.size().width) / 2, y: 400))
}
let blood = NSImage(contentsOfFile: "\(out)/blood-logo.png")!
card("outro", ["A one-pane Markdown editor for macOS"]) {
    let t = text("Written in", font(false, 40), c(0xA6A6A3)), h: CGFloat = 96, w = h * blood.size.width / blood.size.height, gap: CGFloat = 28
    let x = (W - t.size().width - gap - w) / 2, mid: CGFloat = 372
    t.draw(at: NSPoint(x: x, y: mid - t.size().height / 2))
    blood.draw(in: NSRect(x: x + t.size().width + gap, y: mid - h / 2, width: w, height: h))
}
