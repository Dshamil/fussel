import SwiftUI
import AppKit

/// Geometry of the Fussel character in a 100×100 design space: a soft cloud of fluff with two oval eyes
/// and a small grin, traced from the app icon (design/AppIcon.icon). The face sits a little to the right.
enum FusselGeometry {
    /// Centre of the figure; tilting turns him around this point.
    static let center = CGPoint(x: 50, y: 52)
    static let outline: [CGPoint] = [
        (23.3, 48.9), (23.5, 51.0), (21.9, 52.6), (20.4, 54.2), (19.2, 56.0), (18.4, 58.1), (18.0, 60.2), (18.2, 62.4),
        (19.0, 64.5), (20.4, 66.1), (22.3, 67.3), (24.4, 67.7), (26.4, 68.3), (27.2, 70.3), (27.9, 72.4), (29.0, 74.3),
        (30.6, 75.8), (32.5, 76.9), (34.6, 77.5), (36.8, 77.6), (39.0, 77.2), (41.1, 76.8), (42.8, 78.0), (44.5, 79.5),
        (46.4, 80.4), (48.5, 81.0), (50.7, 81.2), (52.9, 81.0), (55.0, 80.5), (57.1, 79.7), (58.9, 78.5), (60.6, 77.1),
        (62.7, 76.6), (64.8, 77.2), (67.0, 77.3), (69.1, 76.8), (71.1, 75.8), (72.9, 74.5), (74.4, 72.9), (75.6, 71.1),
        (76.4, 69.0), (77.0, 66.9), (77.1, 64.7), (77.9, 62.8), (79.8, 61.7), (81.2, 60.0), (81.9, 57.9), (81.9, 55.7),
        (81.5, 53.5), (80.7, 51.5), (79.6, 49.6), (78.3, 47.8), (76.8, 46.2), (75.1, 44.8), (73.5, 43.4), (73.3, 41.3),
        (73.8, 39.1), (73.2, 37.0), (71.9, 35.2), (70.3, 33.7), (68.4, 32.6), (66.4, 31.8), (64.2, 31.4), (62.0, 31.3),
        (60.6, 29.7), (60.8, 27.5), (60.3, 25.4), (58.8, 23.8), (56.8, 23.0), (54.6, 22.8), (52.4, 23.1), (50.3, 23.7),
        (48.2, 24.5), (46.3, 25.6), (44.5, 26.9), (42.8, 28.3), (41.3, 29.8), (39.9, 31.6), (38.2, 32.8), (36.0, 32.4),
        (33.8, 32.5), (31.8, 33.3), (29.8, 34.3), (28.1, 35.6), (26.4, 37.1), (25.0, 38.8), (23.8, 40.6), (22.8, 42.6),
        (22.3, 44.7), (22.4, 46.9),
    ].map { CGPoint(x: $0.0, y: $0.1) }
    static let mouth: [CGPoint] = [
        (54.5, 57.2), (54.7, 58.0), (55.2, 58.6), (55.7, 59.2), (56.3, 59.7), (57.0, 60.0), (57.8, 60.2), (58.6, 60.2),
        (59.3, 60.0), (60.0, 59.7), (60.6, 59.2), (61.2, 58.6), (61.6, 58.0), (61.9, 57.2), (62.1, 56.5), (62.1, 55.7),
        (62.0, 54.9), (61.6, 54.3), (60.8, 54.2), (60.1, 54.5), (59.3, 54.7), (58.6, 54.9), (57.8, 55.1), (57.0, 55.3),
        (56.3, 55.4), (55.5, 55.5), (54.8, 55.8), (54.4, 56.4),
    ].map { CGPoint(x: $0.0, y: $0.1) }
    /// Eye centres, sizes and lean (degrees, clockwise), as in the icon.
    static let eyes: [(center: CGPoint, size: CGSize, angle: Double)] = [
        (CGPoint(x: 47.3, y: 57.2), CGSize(width: 7.5, height: 10.6), -7),
        (CGPoint(x: 68.1, y: 52.9), CGSize(width: 6.2, height: 9.8), -13),
    ]
    /// Where the picture of Fussel (Resources/Fussel.png, cut from the app icon, without his face) sits.
    static let artRect = CGRect(x: 16.16, y: 21.28, width: 67.89, height: 61.87)
    /// How far the eyes move up (negative) or down for a mood.
    static func moodRise(_ mood: MascotMood) -> CGFloat {
        switch mood {
        case .happy: -2
        case .sleepy: 2.2
        default: 0
        }
    }
    /// A smooth closed curve through the points (each corner rounded through the midpoints of its sides).
    static func smooth(_ points: [CGPoint], _ p: (CGFloat, CGFloat) -> CGPoint) -> Path {
        var path = Path()
        func mid(_ i: Int) -> CGPoint {
            let a = points[i % points.count], b = points[(i + 1) % points.count]
            return p((a.x + b.x) / 2, (a.y + b.y) / 2)
        }
        path.move(to: mid(0))
        for i in 1...points.count {
            let c = points[i % points.count]
            path.addQuadCurve(to: mid(i), control: p(c.x, c.y))
        }
        path.closeSubpath()
        return path
    }
    /// An eye as a leaning oval.
    static func eye(_ e: (center: CGPoint, size: CGSize, angle: Double), scale k: CGFloat = 1,
                    offset: CGPoint = .zero, _ p: (CGFloat, CGFloat) -> CGPoint) -> Path {
        let w = e.size.width * k, h = e.size.height * k
        let oval = Path(ellipseIn: CGRect(x: -w / 2, y: -h / 2, width: w, height: h))
            .applying(CGAffineTransform(rotationAngle: e.angle * .pi / 180))
            .applying(CGAffineTransform(translationX: e.center.x + offset.x, y: e.center.y + offset.y))
        let one = p(1, 1), zero = p(0, 0)
        return oval.applying(CGAffineTransform(a: one.x - zero.x, b: 0, c: 0, d: one.y - zero.y, tx: zero.x, ty: zero.y))
    }
}

/// The picture of Fussel from the app icon, without his face, so his eyes and grin can move on top.
/// Preview renders run without the app bundle and take it from the project.
enum FusselArt {
    static let image: NSImage? = {
        if let url = Bundle.main.url(forResource: "Fussel", withExtension: "png") { return NSImage(contentsOf: url) }
        return NSImage(contentsOf: URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
            .appendingPathComponent("Resources/Fussel.png"))
    }()
}

/// Fussel's bedtime: from 23:00 to 6:00 he dozes, looking down.
enum Bedtime {
    static var now: Bool { isNight(Date()) }
    static func isNight(_ date: Date) -> Bool {
        let hour = Calendar.current.component(.hour, from: date)
        return hour >= 23 || hour < 6
    }
}

enum MascotMood: Equatable {
    case idle, busy, happy
    /// Disk almost full.
    case stuffed
    /// CPU running hot.
    case hot
    /// Battery almost empty.
    case sleepy
}

/// Fussel's fluff, eyes and grin, drawn in a square frame. `tilt` leans the whole of him (in degrees).
/// Equatable, so SwiftUI only redraws it when something actually changes.
struct FusselBody: View, Equatable {
    var mood: MascotMood = .idle
    var color: Color = .white
    var eyeColor: Color = Theme.graphite
    var blink = false
    var tilt: Double = 0
    /// Eyes looking to the side, in design units (about ±3 looks around without leaving the face).
    var look: CGFloat = 0
    /// Eyes looking up or down, in design units (about ±2 stays on the face).
    var lookY: CGFloat = 0

    var body: some View {
        Canvas { ctx, size in
            let s = min(size.width, size.height) / 100
            let g = FusselGeometry.self
            func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x * s, y: y * s) }
            ctx.translateBy(x: g.center.x * s, y: g.center.y * s)
            ctx.rotate(by: .degrees(tilt))
            ctx.translateBy(x: -g.center.x * s, y: -g.center.y * s)

            // White Fussel is the picture from the app icon; other colors (Pure) draw his outline.
            if color == .white, let art = FusselArt.image {
                let r = g.artRect
                ctx.draw(Image(nsImage: art), in: CGRect(x: r.minX * s, y: r.minY * s, width: r.width * s, height: r.height * s))
            } else {
                ctx.fill(g.smooth(g.outline, p), with: .color(color))
            }
            // The grin only where it is big enough to read; it follows the eyes a little.
            if s >= 0.3 {
                let m = g.mouth.map { CGPoint(x: $0.x + look * 0.6, y: $0.y + lookY * 0.6) }
                ctx.fill(g.smooth(m, p), with: .color(eyeColor))
            }
            // His eyes never close: moods only move them (up when happy, down when sleepy),
            // and a blink is a quick squint of the ovals.
            let rise = g.moodRise(mood)
            for e in g.eyes {
                var eye = e
                if blink { eye.size.height *= 0.3 }
                ctx.fill(g.eye(eye, offset: CGPoint(x: look, y: lookY + rise), p), with: .color(eyeColor))
            }
        }
    }
}

/// Fussel on the app icon's graphite tile. In the Pure style just Fussel himself, as in the menu bar.
struct FusselMark: View {
    @Environment(\.palette) private var palette
    var mood: MascotMood = .idle
    var blink = false
    /// The color behind him, which his eyes take in the Pure style.
    let background: Color
    let side: CGFloat
    let cornerRadius: CGFloat
    let bodySide: CGFloat

    var body: some View {
        ZStack {
            if palette.isPure {
                FusselBody(mood: mood, color: palette.text, eyeColor: background, blink: blink).equatable()
                    .frame(width: side * 1.25, height: side * 1.25)
                    .offset(y: side * 0.09)
            } else {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous).fill(Theme.graphite)
                    .overlay(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .strokeBorder(Color.white.opacity(palette.isDark ? 0.14 : 0), lineWidth: 1))
                FusselBody(mood: mood, blink: blink).equatable().frame(width: bodySide, height: bodySide)
            }
        }
        .frame(width: side, height: side)
    }
}

/// Monochrome template images of Fussel for the menu bar: plain, with a dot when the weekly check
/// found something, happy after cleaning, and rocking from side to side while he scans.
enum MenuBarIcon {
    static let image: NSImage = make()
    static let imageWithDot: NSImage = make(dot: true)
    static let happy: NSImage = make(happy: true)
    /// At night: looking down, dozing.
    static let asleep: NSImage = make(asleep: true)
    /// Busy frames: he rocks back and forth.
    static let busy: [NSImage] = [0.0, -8, 0, 8].map { make(tilt: $0) }

    private static func make(dot: Bool = false, happy: Bool = false, asleep: Bool = false, tilt: Double = 0) -> NSImage {
        let side: CGFloat = 18
        let img = NSImage(size: NSSize(width: side, height: side), flipped: true) { rect in
            guard let cg = NSGraphicsContext.current?.cgContext else { return false }
            let g = FusselGeometry.self
            // The design spans about x 18…82 and y 23…81; scale that to fill the icon.
            let s = rect.height / 66
            cg.translateBy(x: rect.midX - g.center.x * s, y: rect.midY - g.center.y * s)
            cg.scaleBy(x: s, y: s)
            if dot {
                // The dot gets its own corner: Fussel steps a little down-left and shrinks,
                // so nothing has to be cut out of him.
                cg.setFillColor(NSColor.black.cgColor)
                cg.fillEllipse(in: CGRect(x: 68, y: 20.5, width: 15, height: 15))
                cg.translateBy(x: 44, y: 57)
                cg.scaleBy(x: 0.86, y: 0.86)
                cg.translateBy(x: -44, y: -57)
            }
            cg.translateBy(x: g.center.x, y: g.center.y)
            cg.rotate(by: tilt * .pi / 180)
            cg.translateBy(x: -g.center.x, y: -g.center.y)

            cg.setFillColor(NSColor.black.cgColor)
            cg.setStrokeColor(NSColor.black.cgColor)
            cg.setLineCap(.round)
            let p: (CGFloat, CGFloat) -> CGPoint = { CGPoint(x: $0, y: $1) }
            // His silhouette straight from the icon picture (a template image only uses its shape),
            // or the traced outline if the picture is missing.
            if let art = FusselArt.image {
                art.draw(in: g.artRect, from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
            } else {
                cg.addPath(g.smooth(g.outline, p).cgPath)
                cg.fillPath()
            }

            cg.setBlendMode(.destinationOut)
            // Happy looks up, asleep looks down; the eyes stay open.
            let rise = g.moodRise(happy ? .happy : (asleep ? .sleepy : .idle))
            for e in g.eyes {
                cg.addPath(g.eye(e, scale: 1.15, offset: CGPoint(x: 0, y: rise), p).cgPath)
                cg.fillPath()
            }
            return true
        }
        img.isTemplate = true
        return img
    }
}
