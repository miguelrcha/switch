import AppKit
let S: CGFloat = 1024
let cs = CGColorSpaceCreateDeviceRGB()
let ctx = CGContext(data: nil, width: 1024, height: 1024, bitsPerComponent: 8, bytesPerRow: 0, space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
ctx.translateBy(x: 0, y: S); ctx.scaleBy(x: 1, y: -1) // top-left origin
func c(_ hex: UInt32, _ a: CGFloat = 1) -> CGColor { CGColor(red: CGFloat((hex>>16)&255)/255, green: CGFloat((hex>>8)&255)/255, blue: CGFloat(hex&255)/255, alpha: a) }
func rr(_ r: CGRect, _ rad: CGFloat) -> CGPath { CGPath(roundedRect: r, cornerWidth: rad, cornerHeight: rad, transform: nil) }
func grad(_ path: CGPath, _ cols: [CGColor], _ from: CGPoint, _ to: CGPoint) {
    ctx.saveGState(); ctx.addPath(path); ctx.clip()
    ctx.drawLinearGradient(CGGradient(colorsSpace: cs, colors: cols as CFArray, locations: nil)!, start: from, end: to, options: [])
    ctx.restoreGState()
}
// base squircle
let base = CGRect(x: 100, y: 100, width: 824, height: 824)
let basePath = rr(base, 185)
ctx.saveGState(); ctx.setShadow(offset: CGSize(width: 0, height: 10), blur: 28, color: c(0, 0.45))
ctx.addPath(basePath); ctx.setFillColor(c(0x26292f)); ctx.fillPath(); ctx.restoreGState()
grad(basePath, [c(0x3a3f47), c(0x1c1f24)], CGPoint(x: 0, y: 100), CGPoint(x: 0, y: 924))
ctx.addPath(rr(base.insetBy(dx: 3, dy: 3), 182)); ctx.setStrokeColor(c(0xffffff, 0.14)); ctx.setLineWidth(6); ctx.strokePath()
// back window
let back = CGRect(x: 175, y: 215, width: 500, height: 400)
let backPath = rr(back, 62)
ctx.saveGState(); ctx.setShadow(offset: CGSize(width: 0, height: 6), blur: 18, color: c(0, 0.25))
ctx.addPath(backPath); ctx.setFillColor(c(0x7d8592)); ctx.fillPath(); ctx.restoreGState()
grad(backPath, [c(0x9aa2ae), c(0x6f7784)], CGPoint(x: 0, y: back.minY), CGPoint(x: 0, y: back.maxY))
ctx.addPath(rr(back.insetBy(dx: 2, dy: 2), 60)); ctx.setStrokeColor(c(0xffffff, 0.22)); ctx.setLineWidth(4); ctx.strokePath()
for i in 0..<3 { ctx.setFillColor(c(0x3a3f48, 0.85)); ctx.fillEllipse(in: CGRect(x: 225 + CGFloat(i) * 54, y: 262, width: 36, height: 36)) }
// front window
let front = CGRect(x: 345, y: 390, width: 515, height: 425)
let frontPath = rr(front, 66)
ctx.saveGState(); ctx.setShadow(offset: CGSize(width: 0, height: 16), blur: 34, color: c(0x0b1530, 0.55))
ctx.addPath(frontPath); ctx.setFillColor(c(0x3a8ee6)); ctx.fillPath(); ctx.restoreGState()
grad(frontPath, [c(0x4fb4f4), c(0x1f5fd6)], CGPoint(x: front.minX, y: front.minY), CGPoint(x: front.maxX, y: front.maxY))
// soft top sheen
grad(rr(front, 66), [c(0xffffff, 0.14), c(0xffffff, 0.0)], CGPoint(x: 0, y: front.minY), CGPoint(x: 0, y: front.minY + 160))
ctx.addPath(rr(front.insetBy(dx: 2.5, dy: 2.5), 63)); ctx.setStrokeColor(c(0xffffff, 0.35)); ctx.setLineWidth(5); ctx.strokePath()
for i in 0..<3 { ctx.setFillColor(c(0x173c78, 0.75)); ctx.fillEllipse(in: CGRect(x: 397 + CGFloat(i) * 56, y: 438, width: 38, height: 38)) }
let img = ctx.makeImage()!
try! NSBitmapImageRep(cgImage: img).representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
