import AppKit
import QuartzCore

final class ParadeWindow: NSWindow {
    var horn: NSSound?

    override func orderOut(_ sender: Any?) {
        horn?.stop()
        super.orderOut(sender)
    }
}

enum Parade {
    static let columns = 6, rows = 6
    static let cell = CGSize(width: 840, height: 620)
    static let fps = 16.0
    static let march = Array(repeating: Array(0..<12), count: 3).flatMap { $0 }
    static let poses = march + Array(12..<36) + [35, 35, 35]
    static let duration = Double(poses.count) / fps
    static let tootTimes = [22, 30].map { Double(poses.firstIndex(of: $0)!) / fps }

    static func rect(_ frame: Int) -> CGRect {
        CGRect(x: CGFloat(frame % columns) / CGFloat(columns),
               y: CGFloat(frame / columns) / CGFloat(rows),
               width: 1 / CGFloat(columns), height: 1 / CGFloat(rows))
    }

    @MainActor
    static func perform(on screen: NSScreen, sound: Bool) -> ParadeWindow? {
        guard let url = Bundle.main.url(forResource: "goose-parade", withExtension: "png"),
              let source = CGImageSourceCreateWithURL(url as CFURL, nil),
              let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else { return nil }

        let window = ParadeWindow(contentRect: screen.frame, styleMask: .borderless, backing: .buffered, defer: false)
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
        let width = min(size.width * 1.10, size.height * 1.35)
        goose.bounds.size = CGSize(width: width, height: width * cell.height / cell.width)
        goose.contents = image
        goose.contentsRect = rect(poses.last!)
        goose.magnificationFilter = .linear
        let travel = CAKeyframeAnimation(keyPath: "position.x")
        travel.values = [-width * 0.48, size.width * 0.5, size.width * 0.5]
        travel.keyTimes = [0, NSNumber(value: Double(march.count)/Double(poses.count)), 1]
        travel.duration = duration
        let action = CAKeyframeAnimation(keyPath: "contentsRect")
        action.values = poses.map { NSValue(rect: rect($0)) }
        action.keyTimes = poses.indices.map { NSNumber(value: Double($0)/Double(poses.count)) }
        action.calculationMode = .discrete
        action.duration = duration
        let fade = CAKeyframeAnimation(keyPath: "opacity")
        fade.values = [1, 1, 0]
        fade.keyTimes = [0, NSNumber(value: 1 - 0.16/duration), 1]
        fade.duration = duration
        if sound, let audio = Bundle.main.url(forResource: "toot-toot", withExtension: "wav") {
            window.horn = NSSound(contentsOf: audio, byReference: false)
        }
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        goose.position = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
        goose.opacity = 0
        stage.addSublayer(goose)
        goose.add(travel, forKey: "walk-in")
        goose.add(action, forKey: "performance")
        goose.add(fade, forKey: "curtain")
        CATransaction.commit()
        window.orderFrontRegardless()
        window.horn?.play()
        return window
    }
}
