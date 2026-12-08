import AppKit
import QuartzCore

// Row-major atlas. Normalized contentsRect coordinates start in the top-left.
enum Flight {
    static let columns = 4
    static let rows = 3
    static let frames = columns * rows
    static let cell = CGSize(width: 1200, height: 720)
    static let duration = 2.4

    static func rect(_ frame: Int) -> CGRect {
        CGRect(x: CGFloat(frame % columns) / CGFloat(columns),
               y: CGFloat(frame / columns) / CGFloat(rows),
               width: 1 / CGFloat(columns), height: 1 / CGFloat(rows))
    }

    @MainActor
    static func fly(on screen: NSScreen) -> NSWindow? {
        guard let url = Bundle.main.url(forResource: "goose-flight", withExtension: "png"),
              let source = CGImageSourceCreateWithURL(url as CFURL, nil),
              let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else { return nil }

        let window = NSWindow(contentRect: screen.frame, styleMask: .borderless, backing: .buffered, defer: false)
        window.backgroundColor = .clear
        window.isOpaque = false
        window.hasShadow = false
        window.ignoresMouseEvents = true
        window.animationBehavior = .none
        window.level = .popUpMenu
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        let scene = NSView(frame: CGRect(origin: .zero, size: screen.frame.size))
        let stage = CALayer()
        scene.layer = stage
        scene.wantsLayer = true
        window.contentView = scene
        let goose = CALayer()
        let size = screen.frame.size
        let width = min(size.width * 1.04, size.height * 1.65)
        goose.bounds.size = CGSize(width: width, height: width * cell.height / cell.width)
        goose.contents = image
        goose.contentsRect = rect(0)
        goose.magnificationFilter = .linear
        let travel = CAKeyframeAnimation(keyPath: "position")
        let path = CGMutablePath()
        path.move(to: CGPoint(x: -width / 2, y: size.height * 0.45))
        path.addCurve(to: CGPoint(x: size.width + width / 2, y: size.height * 0.65),
                      control1: CGPoint(x: size.width * 0.25, y: size.height * 0.90),
                      control2: CGPoint(x: size.width * 0.55, y: size.height * 0.21))
        travel.path = path
        travel.duration = duration
        travel.calculationMode = .paced
        let flap = CAKeyframeAnimation(keyPath: "contentsRect")
        flap.values = (0..<frames).map { NSValue(rect: rect($0)) }
        flap.keyTimes = (0..<frames).map { NSNumber(value: Double($0) / Double(frames)) }
        flap.calculationMode = .discrete
        flap.duration = duration / 4
        flap.repeatCount = 4
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        goose.position = CGPoint(x: size.width + width / 2, y: size.height * 0.65)
        stage.addSublayer(goose)
        goose.add(travel, forKey: "cross-screen")
        goose.add(flap, forKey: "wingbeat")
        CATransaction.commit()
        window.orderFrontRegardless()
        return window
    }
}
