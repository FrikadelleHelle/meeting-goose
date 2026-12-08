import SwiftUI
import AppKit

enum Ink {
    static let night = Color(red: 0.105, green: 0.087, blue: 0.22)
    static let blue = Color(red: 0.22, green: 0.22, blue: 0.82)
    static let cream = Color(red: 1, green: 0.965, blue: 0.84)
    static let yellow = Color(red: 1, green: 0.805, blue: 0.24)
    static let orange = Color(red: 1, green: 0.395, blue: 0.19)
    static let pink = Color(red: 1, green: 0.63, blue: 0.78)
}

private func polygon(_ points: [CGPoint]) -> Path {
    var p = Path()
    p.addLines(points)
    p.closeSubpath()
    return p
}

private func star(_ center: CGPoint, tips: Int, outer: CGFloat, inner: CGFloat) -> Path {
    polygon((0..<(tips * 2)).map { i in
        let a = Double(i) * .pi / Double(tips) - .pi / 2
        let r = i.isMultiple(of: 2) ? outer : inner
        return CGPoint(x: center.x + cos(a) * r, y: center.y + sin(a) * r)
    })
}

// A little marching goose drawn in a 400 by 240 print block.
struct Herald: View {
    var body: some View {
        Canvas { ctx, size in
            let scale = min(size.width / 400, size.height / 240)
            ctx.translateBy(x: (size.width - 400 * scale) / 2, y: (size.height - 240 * scale) / 2)
            ctx.scaleBy(x: scale, y: scale)
            func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x, y: y) }
            func paint(_ path: Path, _ color: Color, _ width: CGFloat = 3.8) {
                ctx.fill(path, with: .color(color))
                ctx.stroke(path, with: .color(Ink.night), style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
            }
            func shape(_ color: Color, _ build: (inout Path) -> Void) {
                var p = Path()
                build(&p)
                p.closeSubpath()
                paint(p, color)
            }
            func line(_ points: [CGPoint], _ color: Color = Ink.night, _ width: CGFloat = 3) {
                var p = Path()
                p.addLines(points)
                ctx.stroke(p, with: .color(color), style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
            }
            // Spats and webbed feet, one jauntily in the air.
            paint(polygon([point(189,164),point(202,167),point(189,193),point(169,199),point(171,209),point(143,203),point(147,197),point(139,192),point(163,186),point(178,184)]), Ink.orange)
            paint(polygon([point(220,162),point(231,162),point(233,196),point(258,202),point(265,210),point(253,210),point(256,216),point(221,210),point(218,203)]), Ink.orange)
            // Tail, body, long neck, and head form one silhouette.
            shape(Ink.cream) { p in
                p.move(to: point(80,115))
                p.addQuadCurve(to: point(132,128), control: point(97,127))
                p.addQuadCurve(to: point(202,119), control: point(153,115))
                p.addQuadCurve(to: point(232,77), control: point(232,126))
                p.addQuadCurve(to: point(257,48), control: point(232,52))
                p.addQuadCurve(to: point(283,72), control: point(284,43))
                p.addQuadCurve(to: point(268,88), control: point(284,85))
                p.addQuadCurve(to: point(256,132), control: point(250,91))
                p.addQuadCurve(to: point(222,178), control: point(255,164))
                p.addQuadCurve(to: point(133,157), control: point(170,196))
                p.addQuadCurve(to: point(88,144), control: point(101,154))
                p.addLine(to: point(106,141)); p.addQuadCurve(to: point(75,128), control: point(87,136))
                p.addLine(to: point(98,130)); p.addLine(to: point(80,115))
            }
            // The wing feathers have a scalloped, woodcut edge.
            shape(Ink.cream) { p in
                p.move(to: point(200,143))
                p.addQuadCurve(to: point(151,115), control: point(191,124))
                p.addQuadCurve(to: point(102,80), control: point(121,98))
                p.addQuadCurve(to: point(122,112), control: point(100,96))
                p.addLine(to: point(98,100)); p.addQuadCurve(to: point(127,130), control: point(101,115))
                p.addLine(to: point(107,123)); p.addQuadCurve(to: point(178,157), control: point(131,157))
                p.addQuadCurve(to: point(200,143), control: point(193,157))
            }
            line([point(146,127),point(170,140)])
            line([point(132,127),point(152,140)], Ink.night, 2)
            paint(polygon([point(241,107),point(255,113),point(258,122),point(237,116)]), Ink.orange)
            paint(polygon([point(240,110),point(214,104),point(218,113),point(205,116),point(235,120)]), Ink.orange)
            // Striped party hat.
            paint(polygon([point(231,59),point(236,8),point(267,46)]), Ink.pink)
            line([point(234,31),point(248,24)], Ink.night, 3)
            line([point(233,44),point(255,34)], Ink.night, 3)
            paint(Path(ellipseIn: CGRect(x: 229,y: 2,width: 13,height: 13)), Ink.yellow, 3)
            ctx.fill(Path(ellipseIn: CGRect(x: 265,y: 61,width: 6,height: 8)), with: .color(Ink.night))
            line([point(261,57),point(268,54)], Ink.night, 2)
            paint(polygon([point(280,68),point(301,75),point(283,81),point(273,77)]), Ink.orange)
            // An antique brass speaking trumpet.
            shape(Ink.yellow) { p in
                p.move(to: point(291,72)); p.addLine(to: point(312,63))
                p.addQuadCurve(to: point(342,38), control: point(332,53))
                p.addLine(to: point(355,70)); p.addQuadCurve(to: point(316,72), control: point(331,68))
                p.addLine(to: point(294,79))
            }
            paint(polygon([point(339,39),point(345,35),point(360,70),point(353,73)]), Ink.orange, 3)
            line([point(360,37),point(370,26)], Ink.cream, 4)
            line([point(366,47),point(382,41)], Ink.cream, 4)
            line([point(370,58),point(383,59)], Ink.cream, 4)
        }
        .accessibilityHidden(true)
    }
}

struct Broadside: View {
    var elapsed: Double
    var body: some View {
        Canvas { ctx, size in
            let center = CGPoint(x: size.width * 0.5, y: size.height * 0.32)
            let reach = hypot(size.width, size.height)
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Ink.blue))
            for i in 0..<38 {
                let a = Double(i) * 2 * .pi / 38
                let b = a + 0.065
                let wedge = polygon([center,
                    CGPoint(x: center.x + cos(a) * reach, y: center.y + sin(a) * reach),
                    CGPoint(x: center.x + cos(b) * reach, y: center.y + sin(b) * reach)])
                ctx.fill(wedge, with: .color(.white.opacity(0.055)))
            }
            let colors = [Ink.yellow, Ink.pink, Ink.orange, Ink.cream]
            for i in 0..<68 {
                let x = Double((i * 193 + 31) % 997) / 997 * size.width
                let y = Double((i * 277 + 59) % 991) / 991 * size.height
                let t = min(1, max(0, elapsed / (0.65 + Double(i % 11) * 0.08)))
                let travel = 1 - pow(1 - t, 3)
                var g = ctx
                g.translateBy(x: center.x + (x - center.x) * travel, y: center.y + (y - center.y) * travel)
                g.rotate(by: .degrees(Double(i * 19) + travel * 125))
                let bit: Path
                switch i % 4 {
                case 0: bit = star(.zero, tips: 4, outer: 10, inner: 3)
                case 1: bit = Path(roundedRect: CGRect(x: -3,y: -8,width: 6,height: 16), cornerRadius: 2)
                case 2: bit = Path(ellipseIn: CGRect(x: -3,y: -3,width: 6,height: 6))
                default: bit = polygon([.zero, CGPoint(x: 8,y: 3), CGPoint(x: 1,y: 9)])
                }
                g.fill(bit, with: .color(colors[i % colors.count]))
            }
        }
        .accessibilityHidden(true)
    }
}

struct GooseMedallion: View {
    var body: some View {
        ZStack {
            Canvas { ctx, size in
                let mid = CGPoint(x: size.width / 2, y: size.height * 0.5)
                let r = min(size.width * 0.41, size.height * 0.48)
                ctx.fill(star(mid, tips: 23, outer: r, inner: r * 0.82), with: .color(Ink.yellow))
            }
            Herald()
        }
        .accessibilityHidden(true)
    }
}
