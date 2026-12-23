import AppKit
import CoreGraphics
import Foundation

let iconsetPath = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "AppIcon.iconset"
let fm = FileManager.default
try? fm.removeItem(atPath: iconsetPath)
try fm.createDirectory(atPath: iconsetPath, withIntermediateDirectories: true)

/// 淺藍底、白色房子裡一支溫度計，全部單色平塗；座標取自 1024 格線 (原點在左上)
func renderIcon(pixelSize: Int) -> Data? {
    let s = CGFloat(pixelSize)
    guard let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: pixelSize,
        pixelsHigh: pixelSize,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    ), let ctx = NSGraphicsContext(bitmapImageRep: rep)?.cgContext else {
        return nil
    }

    ctx.setAllowsAntialiasing(true)
    ctx.setShouldAntialias(true)
    ctx.translateBy(x: 0, y: s)
    ctx.scaleBy(x: s / 1024, y: -s / 1024)
    func fill(_ hex: Int, _ path: CGPath) {
        ctx.setFillColor(red: CGFloat(hex >> 16 & 0xFF) / 255, green: CGFloat(hex >> 8 & 0xFF) / 255, blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        ctx.addPath(path)
        ctx.fillPath()
    }
    func rounded(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ r: CGFloat) -> CGPath {
        CGPath(roundedRect: CGRect(x: x, y: y, width: w, height: h), cornerWidth: r, cornerHeight: r, transform: nil)
    }
    func circle(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) -> CGPath { rounded(x - r, y - r, r * 2, r * 2, r) }
    func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x, y: y) }

    // 1. 底板
    fill(0xBFDCE3, rounded(100, 100, 824, 824, 186))

    // 2. 房子
    let house = CGMutablePath()
    house.move(to: point(512, 226))
    house.addLine(to: point(812, 480))
    house.addQuadCurve(to: point(806, 500), control: point(826, 494))
    house.addLine(to: point(752, 500))
    house.addLine(to: point(752, 760))
    house.addQuadCurve(to: point(716, 796), control: point(752, 796))
    house.addLine(to: point(308, 796))
    house.addQuadCurve(to: point(272, 760), control: point(272, 796))
    house.addLine(to: point(272, 500))
    house.addLine(to: point(218, 500))
    house.addQuadCurve(to: point(212, 480), control: point(198, 494))
    house.closeSubpath()
    fill(0xFFFFFF, house)

    // 3. 溫度計：外殼、紅色球部與液柱
    fill(0x2E4750, rounded(456, 364, 112, 320, 56))
    fill(0x2E4750, circle(512, 674, 104))
    fill(0xD9503F, circle(512, 672, 68))
    fill(0xD9503F, rounded(488, 470, 48, 190, 24))

    guard let cgImage = ctx.makeImage() else { return nil }
    return NSBitmapImageRep(cgImage: cgImage).representation(using: .png, properties: [:])
}

let sizes: [(String, Int)] = [
    ("icon_16x16.png", 16),
    ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32),
    ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128),
    ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256),
    ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512),
    ("icon_512x512@2x.png", 1024),
]

for (name, px) in sizes {
    let dest = URL(fileURLWithPath: iconsetPath).appendingPathComponent(name).path
    if let data = renderIcon(pixelSize: px) {
        try? data.write(to: URL(fileURLWithPath: dest))
    }
}

print("Generated app icons in \(iconsetPath)")
