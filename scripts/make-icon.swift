// Draws the app icon and writes Resources/AppIcon.icns. Run with `make icon`.
import AppKit

func drawIcon(pixels: Int) -> Data {
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels, bitsPerSample: 8,
        samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
        bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let scale = CGFloat(pixels) / 1024
    NSGraphicsContext.current!.cgContext.scaleBy(x: scale, y: scale)

    let page = NSRect(x: 100, y: 100, width: 824, height: 824)
    NSBezierPath(roundedRect: page, xRadius: 185, yRadius: 185).addClip()
    NSColor.white.setFill()
    page.fill()
    NSColor(srgbRed: 0.93, green: 0.26, blue: 0.24, alpha: 1).setFill()
    NSRect(x: 100, y: 704, width: 824, height: 220).fill()

    // Seven columns of days, weekends lighter, one day marked.
    for row in 0..<4 {
        for column in 0..<7 {
            let marked = row == 1 && column == 2
            let size: CGFloat = marked ? 88 : 56
            let center = NSPoint(x: 200 + CGFloat(column) * 104, y: 602 - CGFloat(row) * 126)
            let color = marked
                ? NSColor(srgbRed: 0.93, green: 0.26, blue: 0.24, alpha: 1)
                : NSColor(white: column > 4 ? 0.78 : 0.35, alpha: 1)
            color.setFill()
            NSBezierPath(ovalIn: NSRect(
                x: center.x - size / 2, y: center.y - size / 2, width: size, height: size)).fill()
        }
    }
    return rep.representation(using: .png, properties: [:])!
}

let iconset = FileManager.default.temporaryDirectory
    .appendingPathComponent("AppIcon-\(UUID().uuidString).iconset")
try FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)
for size in [16, 32, 128, 256, 512] {
    try drawIcon(pixels: size).write(to: iconset.appendingPathComponent("icon_\(size)x\(size).png"))
    try drawIcon(pixels: size * 2).write(to: iconset.appendingPathComponent("icon_\(size)x\(size)@2x.png"))
}
let iconutil = try Process.run(
    URL(fileURLWithPath: "/usr/bin/iconutil"),
    arguments: ["-c", "icns", iconset.path, "-o", "Resources/AppIcon.icns"])
iconutil.waitUntilExit()
try FileManager.default.removeItem(at: iconset)
exit(iconutil.terminationStatus)
