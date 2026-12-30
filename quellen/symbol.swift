// Setzt trebuchet.png auf den Hintergrund und baut das App-Symbol.
// Aufruf: swift symbol.swift <trebuchet.png> <ausgabe.icns>
import AppKit
let bild = NSImage(contentsOfFile: CommandLine.arguments[1])!
func c(_ r: Double, _ g: Double, _ b: Double, _ a: Double = 1) -> NSColor { NSColor(srgbRed: r/255, green: g/255, blue: b/255, alpha: a) }
func draw() {  // Koordinaten 1024 x 1024, Ursprung unten links
  let box = NSBezierPath(roundedRect: NSRect(x: 100, y: 100, width: 824, height: 824), xRadius: 185, yRadius: 185)
  NSGraphicsContext.saveGraphicsState()
  let s = NSShadow(); s.shadowColor = c(0,0,0,0.35); s.shadowBlurRadius = 24; s.shadowOffset = NSSize(width: 0, height: -10); s.set(); c(16,28,58).setFill(); box.fill()
  NSGraphicsContext.restoreGraphicsState()
  NSGraphicsContext.saveGraphicsState(); box.addClip()
  NSGradient(colors: [c(46,84,150), c(14,24,52)])!.draw(in: box, angle: -90)
  c(9,16,36).setFill(); let hill = NSBezierPath(); hill.move(to: NSPoint(x: 100, y: 100)); hill.line(to: NSPoint(x: 100, y: 270)); hill.curve(to: NSPoint(x: 924, y: 250), controlPoint1: NSPoint(x: 380, y: 330), controlPoint2: NSPoint(x: 640, y: 300)); hill.line(to: NSPoint(x: 924, y: 100)); hill.close(); hill.fill()
  NSGraphicsContext.restoreGraphicsState()
  let k = 700.0  // Kantenlaenge des Trebuchets
  NSGraphicsContext.saveGraphicsState()
  let g = NSShadow(); g.shadowColor = c(0,0,0,0.45); g.shadowBlurRadius = 18; g.shadowOffset = NSSize(width: 0, height: -8); g.set()
  bild.draw(in: NSRect(x: 512-k/2, y: 512-k/2, width: k, height: k), from: .zero, operation: .sourceOver, fraction: 1)
  NSGraphicsContext.restoreGraphicsState()
}
func png(_ px: Int) -> Data {
  let r = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
  NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: r); NSGraphicsContext.current?.imageInterpolation = .high
  let t = NSAffineTransform(); t.scale(by: CGFloat(px)/1024); t.concat(); draw(); NSGraphicsContext.current?.flushGraphics()
  return r.representation(using: .png, properties: [:])!
}
let out = CommandLine.arguments[2], dir = NSTemporaryDirectory() + "aoe2-\(getpid()).iconset"
try! FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
for n in [16,32,128,256,512] { try! png(n).write(to: URL(fileURLWithPath: "\(dir)/icon_\(n)x\(n).png")); try! png(n*2).write(to: URL(fileURLWithPath: "\(dir)/icon_\(n)x\(n)@2x.png")) }
let p = Process(); p.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil"); p.arguments = ["-c", "icns", dir, "-o", out]; try! p.run(); p.waitUntilExit()
try? FileManager.default.removeItem(atPath: dir); exit(p.terminationStatus)
