#!/usr/bin/env swift
// Source of this fork's app icons and remote illustrations.
//
// Everything here is drawn from scratch with vector paths. It does not use the
// official SayAll logo, product photos, or SF Symbols. Edit this file and run
//
//     swift scripts/generate-fork-artwork.swift
//
// to regenerate the images in Resources/. File names match upstream so that
// merges, saved icon choices and the packaging checks keep working.
//
// SPDX-License-Identifier: GPL-3.0-only

import AppKit
import Foundation

let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
let resources = CommandLine.arguments.count > 1
    ? URL(fileURLWithPath: CommandLine.arguments[1])
    : root.appendingPathComponent("Resources")

// MARK: Helpers

func color(_ hex: UInt32, _ alpha: CGFloat = 1) -> CGColor {
    CGColor(
        srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
        green: CGFloat((hex >> 8) & 0xFF) / 255,
        blue: CGFloat(hex & 0xFF) / 255,
        alpha: alpha
    )
}

let sRGB = CGColorSpace(name: CGColorSpace.sRGB)!

/// Renders with a top-left origin in `canvas` units, scaled to `pixels` wide.
func render(canvas: CGSize, pixelsWide: Int, _ draw: (CGContext) -> Void) -> CGImage {
    let scale = CGFloat(pixelsWide) / canvas.width
    let height = Int((canvas.height * scale).rounded())
    let context = CGContext(
        data: nil, width: pixelsWide, height: height, bitsPerComponent: 8, bytesPerRow: 0,
        space: sRGB, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    )!
    context.interpolationQuality = .high
    context.translateBy(x: 0, y: CGFloat(height))
    context.scaleBy(x: scale, y: -scale)
    draw(context)
    return context.makeImage()!
}

func writePNG(_ image: CGImage, to url: URL) throws {
    let data = NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])!
    try data.write(to: url)
}

func fillGradient(_ context: CGContext, _ path: CGPath, _ colors: [CGColor], from: CGPoint, to: CGPoint) {
    context.saveGState()
    context.addPath(path)
    context.clip()
    let gradient = CGGradient(colorsSpace: sRGB, colors: colors as CFArray, locations: nil)!
    context.drawLinearGradient(
        gradient, start: from, end: to,
        options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
    )
    context.restoreGState()
}

func circle(_ x: CGFloat, _ y: CGFloat, _ radius: CGFloat) -> CGRect {
    CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)
}

func rounded(_ rect: CGRect, _ radius: CGFloat) -> CGPath {
    CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil)
}

// MARK: App icon — a microphone whose capsule is a remote control

struct IconTheme {
    let background: [CGColor]
    let stand: CGColor
    let capsule: [CGColor]
    let controls: CGColor
    let capsuleShadow: CGColor
    let accent = color(0xFF7452)
}

let darkTheme = IconTheme(
    background: [color(0x17686B), color(0x0B2B33)],
    stand: color(0x8FD3C8),
    capsule: [color(0xFFFBF3), color(0xE9E1D2)],
    controls: color(0x12454C),
    capsuleShadow: color(0x03161B, 0.45)
)
let lightTheme = IconTheme(
    background: [color(0xFFFAF0), color(0xEBDFC9)],
    stand: color(0x2F8583),
    capsule: [color(0x1A5E64), color(0x0D353D)],
    controls: color(0xF7F0E3),
    capsuleShadow: color(0x4A3B1E, 0.28)
)

/// Draws the symbol in a 1024 box. `simplified` drops the smallest marks for 16–32 px layers.
func drawSymbol(_ context: CGContext, theme: IconTheme, simplified: Bool) {
    // Stand: cradle, stem and base.
    context.setStrokeColor(theme.stand)
    context.setLineCap(.round)
    context.setLineWidth(simplified ? 62 : 46)
    let cradle = CGMutablePath()
    cradle.move(to: CGPoint(x: 296, y: 500))
    cradle.addLine(to: CGPoint(x: 296, y: 530))
    cradle.addArc(center: CGPoint(x: 512, y: 530), radius: 216, startAngle: .pi, endAngle: 0, clockwise: true)
    cradle.addLine(to: CGPoint(x: 728, y: 500))
    cradle.move(to: CGPoint(x: 512, y: 746))
    cradle.addLine(to: CGPoint(x: 512, y: 838))
    cradle.move(to: CGPoint(x: 398, y: 838))
    cradle.addLine(to: CGPoint(x: 626, y: 838))
    context.addPath(cradle)
    context.strokePath()

    // Remote body.
    let body = CGRect(x: 378, y: 170, width: 268, height: 492)
    let bodyPath = rounded(body, 122)
    context.saveGState()
    if !simplified {
        // Shadows ignore the current transform: scale them by hand, and use a negative
        // height so that they fall downward in this flipped context.
        let scale = abs(context.ctm.d)
        context.setShadow(offset: CGSize(width: 0, height: -14 * scale), blur: 36 * scale, color: theme.capsuleShadow)
    }
    context.addPath(bodyPath)
    context.setFillColor(theme.capsule[1])
    context.fillPath()
    context.restoreGState()
    fillGradient(context, bodyPath, theme.capsule, from: CGPoint(x: 512, y: 170), to: CGPoint(x: 512, y: 662))

    // Direction ring with a coral centre.
    context.setStrokeColor(theme.controls)
    context.setLineWidth(simplified ? 44 : 34)
    context.strokeEllipse(in: circle(512, 310, simplified ? 66 : 70))
    context.setFillColor(theme.accent)
    context.fillEllipse(in: circle(512, 310, simplified ? 34 : 30))

    // Buttons.
    guard !simplified else {
        context.setFillColor(theme.controls)
        context.addPath(rounded(CGRect(x: 446, y: 494, width: 132, height: 52), 26))
        context.fillPath()
        return
    }
    context.setFillColor(theme.controls)
    for y: CGFloat in [462, 532] {
        context.fillEllipse(in: circle(466, y, 24))
    }
    context.addPath(rounded(CGRect(x: 534, y: 438, width: 48, height: 118), 24))
    context.fillPath()
}

func drawIcon(_ context: CGContext, theme: IconTheme, plate: CGRect, corner: CGFloat, simplified: Bool) {
    let platePath = corner > 0 ? NSBezierPathCompat.continuous(plate, corner) : CGPath(rect: plate, transform: nil)
    fillGradient(
        context, platePath, theme.background,
        from: CGPoint(x: plate.minX, y: plate.minY), to: CGPoint(x: plate.maxX * 0.75, y: plate.maxY)
    )
    context.saveGState()
    let scale = plate.width / 1024 * (corner > 0 ? 1 : 0.94)
    context.translateBy(x: plate.midX, y: plate.midY)
    context.scaleBy(x: scale, y: scale)
    context.translateBy(x: -512, y: -515)
    drawSymbol(context, theme: theme, simplified: simplified)
    context.restoreGState()
}

/// Rounded square with smoothly blended corners (a superellipse-style curve).
enum NSBezierPathCompat {
    static func continuous(_ rect: CGRect, _ radius: CGFloat) -> CGPath {
        let path = CGMutablePath()
        let reach = min(radius * 1.35, rect.width / 2)
        let pull = reach * 0.30
        let (l, r, t, b) = (rect.minX, rect.maxX, rect.minY, rect.maxY)
        path.move(to: CGPoint(x: l + reach, y: t))
        path.addLine(to: CGPoint(x: r - reach, y: t))
        path.addCurve(to: CGPoint(x: r, y: t + reach), control1: CGPoint(x: r - pull, y: t), control2: CGPoint(x: r, y: t + pull))
        path.addLine(to: CGPoint(x: r, y: b - reach))
        path.addCurve(to: CGPoint(x: r - reach, y: b), control1: CGPoint(x: r, y: b - pull), control2: CGPoint(x: r - pull, y: b))
        path.addLine(to: CGPoint(x: l + reach, y: b))
        path.addCurve(to: CGPoint(x: l, y: b - reach), control1: CGPoint(x: l + pull, y: b), control2: CGPoint(x: l, y: b - pull))
        path.addLine(to: CGPoint(x: l, y: t + reach))
        path.addCurve(to: CGPoint(x: l + reach, y: t), control1: CGPoint(x: l, y: t + pull), control2: CGPoint(x: l + pull, y: t))
        path.closeSubpath()
        return path
    }
}

let iconCanvas = CGSize(width: 1024, height: 1024)

/// Full-bleed square: macOS applies its own mask to the packaged icon.
func squareIcon(_ pixels: Int) -> CGImage {
    render(canvas: iconCanvas, pixelsWide: pixels) {
        drawIcon($0, theme: darkTheme, plate: CGRect(origin: .zero, size: iconCanvas), corner: 0, simplified: pixels <= 32)
    }
}

/// Rounded with transparent corners: used in Settings, the Dock and the Intel package.
func roundedIcon(_ pixels: Int, theme: IconTheme, inset: CGFloat) -> CGImage {
    // 64 units is a whole pixel at 16 px, which keeps small edges crisp.
    let inset = pixels <= 32 ? max(inset, 64) : inset
    return render(canvas: iconCanvas, pixelsWide: pixels) {
        let plate = CGRect(origin: .zero, size: iconCanvas).insetBy(dx: inset, dy: inset)
        drawIcon($0, theme: theme, plate: plate, corner: plate.width * 0.225, simplified: pixels <= 32)
    }
}

func writeICNS(_ name: String, image: (Int) -> CGImage) throws {
    let work = FileManager.default.temporaryDirectory.appendingPathComponent("fork-artwork-\(UUID().uuidString)")
    let iconset = work.appendingPathComponent("\(name).iconset")
    try FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: work) }
    for points in [16, 32, 128, 256, 512] {
        try writePNG(image(points), to: iconset.appendingPathComponent("icon_\(points)x\(points).png"))
        try writePNG(image(points * 2), to: iconset.appendingPathComponent("icon_\(points)x\(points)@2x.png"))
    }
    let process = Process()
    process.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
    process.arguments = ["--convert", "icns", "--output",
                         resources.appendingPathComponent("\(name).icns").path, iconset.path]
    try process.run()
    process.waitUntilExit()
    guard process.terminationStatus == 0 else { fatalError("iconutil failed for \(name)") }
}

// MARK: Remote illustrations

/// Simplified drawings of the two supported button layouts. Button centres follow
/// the coordinates in RemoteMappingCanvas and OnboardingView, on a 1024 × 1536 canvas.
struct RemoteDrawing {
    let body: CGRect
    let topY: CGFloat
    let powerX: CGFloat
    let voiceX: CGFloat
    let ringY: CGFloat
    /// One model has dark top keys and a coloured power mark; the other has light outlined keys.
    let darkTopKeys: Bool
}

func strokeMark(_ context: CGContext, _ ink: CGColor, width: CGFloat = 6, _ build: (CGMutablePath) -> Void) {
    let path = CGMutablePath()
    build(path)
    context.setStrokeColor(ink)
    context.setLineWidth(width)
    context.setLineCap(.round)
    context.setLineJoin(.round)
    context.addPath(path)
    context.strokePath()
}

func drawRemote(_ context: CGContext, _ remote: RemoteDrawing) {
    let ink = color(0xF1F4F5)
    let key = color(0x2B3439)
    let keyEdge = color(0x161C20)

    // Body: flat, with a slim edge line instead of photographic shading.
    let body = rounded(remote.body, 58)
    fillGradient(context, body, [color(0xDFE5E7), color(0xBFC8CC)],
                 from: CGPoint(x: 512, y: remote.body.minY), to: CGPoint(x: 512, y: remote.body.maxY))
    context.addPath(rounded(remote.body.insetBy(dx: 5, dy: 5), 53))
    context.setStrokeColor(color(0x94A1A7))
    context.setLineWidth(10)
    context.strokePath()

    func keyDisc(_ x: CGFloat, _ y: CGFloat, _ radius: CGFloat, light: Bool = false) {
        context.setFillColor(light ? color(0xEEF2F3) : key)
        context.fillEllipse(in: circle(x, y, radius))
        context.setStrokeColor(light ? color(0x5D6A70) : keyEdge)
        context.setLineWidth(5)
        context.strokeEllipse(in: circle(x, y, radius - 2.5))
    }

    // Power and voice.
    let topInk = remote.darkTopKeys ? ink : keyEdge
    keyDisc(remote.powerX, remote.topY, 41, light: !remote.darkTopKeys)
    keyDisc(remote.voiceX, remote.topY, 41, light: !remote.darkTopKeys)
    strokeMark(context, remote.darkTopKeys ? color(0xFF7452) : topInk) {
        $0.addArc(center: CGPoint(x: remote.powerX, y: remote.topY + 2), radius: 16,
                  startAngle: -.pi / 2 + 0.65, endAngle: -.pi / 2 - 0.65 + 2 * .pi, clockwise: false)
        $0.move(to: CGPoint(x: remote.powerX, y: remote.topY - 19))
        $0.addLine(to: CGPoint(x: remote.powerX, y: remote.topY - 2))
    }
    context.setFillColor(topInk)
    context.addPath(rounded(CGRect(x: remote.voiceX - 7.5, y: remote.topY - 22, width: 15, height: 27), 7.5))
    context.fillPath()
    strokeMark(context, topInk, width: 5) {
        $0.addArc(center: CGPoint(x: remote.voiceX, y: remote.topY - 2), radius: 15, startAngle: .pi, endAngle: 0, clockwise: true)
        $0.move(to: CGPoint(x: remote.voiceX, y: remote.topY + 13))
        $0.addLine(to: CGPoint(x: remote.voiceX, y: remote.topY + 21))
    }

    // Direction ring and centre key.
    keyDisc(512, remote.ringY, 145)
    context.setFillColor(color(0x3A454B))
    context.fillEllipse(in: circle(512, remote.ringY, 73))
    context.setStrokeColor(keyEdge)
    context.setLineWidth(5)
    context.strokeEllipse(in: circle(512, remote.ringY, 73))
    context.setFillColor(color(0x9FB0B7))
    for (dx, dy) in [(0, -109), (0, 109), (-109, 0), (109, 0)] as [(CGFloat, CGFloat)] {
        context.fillEllipse(in: circle(512 + dx, remote.ringY + dy, 6))
    }

    // Back, home, menu.
    for y: CGFloat in [591, 723, 856] { keyDisc(439, y, 56) }
    strokeMark(context, ink) {
        $0.move(to: CGPoint(x: 447, y: 574)); $0.addLine(to: CGPoint(x: 430, y: 591)); $0.addLine(to: CGPoint(x: 447, y: 608))
    }
    strokeMark(context, ink) {
        $0.move(to: CGPoint(x: 420, y: 723)); $0.addLine(to: CGPoint(x: 439, y: 705)); $0.addLine(to: CGPoint(x: 458, y: 723))
        $0.move(to: CGPoint(x: 426, y: 720)); $0.addLine(to: CGPoint(x: 426, y: 740))
        $0.addLine(to: CGPoint(x: 452, y: 740)); $0.addLine(to: CGPoint(x: 452, y: 720))
    }
    strokeMark(context, ink) {
        for y: CGFloat in [844, 856, 868] {
            $0.move(to: CGPoint(x: 423, y: y)); $0.addLine(to: CGPoint(x: 455, y: y))
        }
    }

    // Volume rocker.
    let rocker = CGRect(x: 529, y: 534, width: 113, height: 247)
    context.addPath(rounded(rocker, 56))
    context.setFillColor(key)
    context.fillPath()
    context.addPath(rounded(rocker.insetBy(dx: 2.5, dy: 2.5), 54))
    context.setStrokeColor(keyEdge)
    context.setLineWidth(5)
    context.strokePath()
    strokeMark(context, ink) {
        $0.move(to: CGPoint(x: 569, y: 591)); $0.addLine(to: CGPoint(x: 602, y: 591))
        $0.move(to: CGPoint(x: 585.5, y: 574.5)); $0.addLine(to: CGPoint(x: 585.5, y: 607.5))
        $0.move(to: CGPoint(x: 569, y: 723)); $0.addLine(to: CGPoint(x: 602, y: 723))
    }

    // Screen key.
    keyDisc(585.5, 856, 56)
    strokeMark(context, ink, width: 5.5) {
        $0.addPath(rounded(CGRect(x: 564, y: 838, width: 43, height: 29), 6))
        $0.move(to: CGPoint(x: 575, y: 876)); $0.addLine(to: CGPoint(x: 596, y: 876))
    }
}

func remoteImage(_ remote: RemoteDrawing) -> CGImage {
    render(canvas: CGSize(width: 1024, height: 1536), pixelsWide: 1024) { drawRemote($0, remote) }
}

// MARK: Output

let icons = resources.appendingPathComponent("AppIcons")
let darkRounded = roundedIcon(1024, theme: darkTheme, inset: 36)
try writePNG(squareIcon(1024), to: resources.appendingPathComponent("AppIcon.png"))
try writePNG(darkRounded, to: icons.appendingPathComponent("faceted-duck.png"))
// The Intel package icon must stay byte-identical to the bundled default icon.
try writePNG(darkRounded, to: resources.appendingPathComponent("AppIcon-intel.png"))
try writePNG(roundedIcon(1024, theme: lightTheme, inset: 92), to: icons.appendingPathComponent("standard.png"))
try writeICNS("AppIcon", image: squareIcon)
try writeICNS("AppIcon-intel") { roundedIcon($0, theme: darkTheme, inset: 36) }

try writePNG(remoteImage(RemoteDrawing(
    body: CGRect(x: 327, y: 66, width: 370, height: 1425), topY: 159, powerX: 425, voiceX: 600, ringY: 378, darkTopKeys: true
)), to: resources.appendingPathComponent("RC001-remote-photo.png"))
try writePNG(remoteImage(RemoteDrawing(
    body: CGRect(x: 338, y: 73, width: 348, height: 1437), topY: 157, powerX: 420, voiceX: 603, ringY: 374, darkTopKeys: false
)), to: resources.appendingPathComponent("RC003-remote-photo.png"))
print("Wrote fork artwork to \(resources.path)")
