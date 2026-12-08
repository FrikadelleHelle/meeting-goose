import Foundation

enum Gait {
    static let frames = 12
    static let advance = 8.0          // Drawing units per walking pose.
    static let drawingWidth = 336.0

    static func foot(frame: Int, far: Bool) -> (offset: Double, lift: Double) {
        let phase = (frame + (far ? 0 : frames / 2)) % frames
        let half = frames / 2
        let reach = advance * Double(half) / 2
        if phase <= half {
            return (reach - Double(phase) * advance, 0)
        }
        let t = Double(phase - half) / Double(half)
        return (-reach + 2 * reach * t*t*(3-2*t), 17*sin(.pi*t))
    }
}

// One clock advances both the sprite cell and its desktop position.
struct ParadeTrack {
    static let fps = 16.0
    static let walkTime = 2.25
    static let finale = Array(12..<36) + [35, 35, 35]
    static let duration = walkTime + Double(finale.count) / fps
    static let tootTimes = [22,30].map { walkTime + Double($0 - 12) / fps }

    let width: CGFloat
    let walkFrames: Int
    let poses: [Int]
    let centers: [CGFloat]
    let times: [Double]

    init(stage: CGSize) {
        width = min(stage.width * 1.10, stage.height * 1.35)
        let advance = width / Gait.drawingWidth * Gait.advance
        let stop = stage.width / 2
        // Leave the beak and part of the head visible on the very first pose.
        let count = Int(floor((stop + width * 0.19) / advance))
        walkFrames = count
        // End at phase zero (both feet down), including on ultrawide displays.
        let first = (Gait.frames - count % Gait.frames) % Gait.frames
        poses = (0..<count).map { (first + $0) % Gait.frames } + Self.finale
        centers = (0..<count).map { stop - Double(count-$0) * advance }
            + [CGFloat](repeating: stop, count: Self.finale.count)
        times = (0..<count).map { Double($0) * Self.walkTime / Double(count) }
            + Self.finale.indices.map { Self.walkTime + Double($0) / Self.fps }
    }
}
