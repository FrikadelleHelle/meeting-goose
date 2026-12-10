import AppKit

enum MeetingDisplay {
    static func largestIndex(in displays: [(panel: CGSize, desktop: CGSize)]) -> Int? {
        guard !displays.isEmpty else { return nil }
        // Compare every display in the same units. Keep the primary (first)
        // display on a tie, even if another display has keyboard focus.
        let physical = displays.allSatisfy { $0.panel.width > 0 && $0.panel.height > 0 }
        let sizes = displays.map { display in
            physical ? hypot(display.panel.width, display.panel.height)
                     : display.desktop.width * display.desktop.height
        }
        return sizes.indices.reduce(0) { sizes[$1] > sizes[$0] ? $1 : $0 }
    }

    @MainActor static var largest: NSScreen? {
        let screens = NSScreen.screens
        let measurements = screens.map { screen in
            let id = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber
            return (panel: id.map { CGDisplayScreenSize($0.uint32Value) } ?? .zero,
                    desktop: screen.frame.size)
        }
        return largestIndex(in: measurements).map { screens[$0] }
    }
}
