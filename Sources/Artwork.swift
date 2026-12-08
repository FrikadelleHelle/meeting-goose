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
