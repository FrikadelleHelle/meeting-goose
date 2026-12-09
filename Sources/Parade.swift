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
    static let cell = CGSize(width: 420, height: 310)
    static let spriteSheet: CGImage? = {
        guard let url = Bundle.main.url(forResource: "goose-parade", withExtension: "png"),
              let source = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
        return CGImageSourceCreateImageAtIndex(source, 0, nil)
    }()

    static func rect(_ frame: Int) -> CGRect {
        // The PNG is indexed from the top; this macOS layer samples from the bottom.
        CGRect(x: CGFloat(frame % columns) / CGFloat(columns),
               y: CGFloat(rows - 1 - frame / columns) / CGFloat(rows),
               width: 1 / CGFloat(columns), height: 1 / CGFloat(rows))
    }

    @MainActor
    static func perform(on screen: NSScreen, sound: Bool) -> ParadeWindow? {
        guard let image = spriteSheet else { return nil }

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
        let track = ParadeTrack(stage: size)
        let width = track.width
        let duration = ParadeTrack.duration
        goose.bounds.size = CGSize(width: width, height: width * cell.height / cell.width)
        goose.contents = image
        goose.contentsRect = rect(track.poses.last!)
        goose.magnificationFilter = .nearest
        goose.minificationFilter = .nearest
        let travel = CAKeyframeAnimation(keyPath: "position.x")
        let ticks = track.times.map { NSNumber(value: $0/duration) }
        travel.values = track.centers.map { NSNumber(value: $0) }
        travel.keyTimes = ticks
        travel.calculationMode = .discrete
        travel.duration = duration
        let action = CAKeyframeAnimation(keyPath: "contentsRect")
        action.values = track.poses.map { NSValue(rect: rect($0)) }
        action.keyTimes = ticks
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
        CATransaction.flush()
        window.horn?.play()
        return window
    }
}
