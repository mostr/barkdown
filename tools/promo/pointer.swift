import AppKit
_ = NSApplication.shared
var hot: [[Double]] = []
for (n, c) in [("arrow", NSCursor.arrow), ("beam", NSCursor.iBeam)] {
    let Z = 1920.0 / 1120.0, i = c.image, w = Int((i.size.width * Z).rounded(.up)), h = Int((i.size.height * Z).rounded(.up))
    let r = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: w, pixelsHigh: h, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState(); NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: r); NSGraphicsContext.current!.imageInterpolation = .high
    i.draw(in: NSRect(x: 0, y: 0, width: w, height: h)); NSGraphicsContext.restoreGraphicsState()
    try! r.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: "cap/\(n).png")); hot.append([c.hotSpot.x * Z, c.hotSpot.y * Z])
    print(n, w, h, c.hotSpot, i.representations.map { $0.pixelsWide })
}
try! JSONSerialization.data(withJSONObject: hot).write(to: URL(fileURLWithPath: "cap/hot.json"))
