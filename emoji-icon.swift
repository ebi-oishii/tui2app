// Render an emoji as a macOS app icon (1024x1024, dark squircle background).
// usage: swift emoji-icon.swift <emoji> <output.png>
import AppKit

guard CommandLine.arguments.count == 3 else {
    print("usage: swift emoji-icon.swift <emoji> <output.png>")
    exit(1)
}
let emoji = CommandLine.arguments[1]

let size: CGFloat = 1024
let image = NSImage(size: NSSize(width: size, height: size))
image.lockFocus()

// macOS Big Sur-style squircle: 824x824 content area on a 1024 canvas
let inset: CGFloat = 100
let rect = CGRect(x: inset, y: inset, width: size - inset * 2, height: size - inset * 2)
let squircle = NSBezierPath(roundedRect: rect, xRadius: 185, yRadius: 185)
squircle.addClip()

// dark terminal-style gradient background
NSGradient(
    starting: NSColor(calibratedRed: 0.16, green: 0.17, blue: 0.22, alpha: 1.0),
    ending: NSColor(calibratedRed: 0.09, green: 0.10, blue: 0.13, alpha: 1.0)
)!.draw(in: rect, angle: -90)

// subtle inner highlight
NSColor(white: 1.0, alpha: 0.08).setStroke()
let highlight = NSBezierPath(roundedRect: rect.insetBy(dx: 3, dy: 3), xRadius: 182, yRadius: 182)
highlight.lineWidth = 6
highlight.stroke()

// the emoji, big and centered
let str = emoji as NSString
let attrs: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 460)]
let strSize = str.size(withAttributes: attrs)
str.draw(
    at: NSPoint(x: (size - strSize.width) / 2, y: (size - strSize.height) / 2),
    withAttributes: attrs
)

image.unlockFocus()
let rep = NSBitmapImageRep(data: image.tiffRepresentation!)!
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[2]))
