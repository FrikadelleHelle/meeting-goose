import AppKit
import SwiftUI

final class PosterWindow: NSWindow {
    var escape: () -> Void = {}
    override var canBecomeKey: Bool { true }
    override func keyDown(with event: NSEvent) {
        if event.keyCode == 53 { escape() }
        else { super.keyDown(with: event) }
    }
    override func cancelOperation(_ sender: Any?) { escape() }
}

@MainActor
final class GooseApp: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let watch = CalendarWatch()
    private var status: NSStatusItem!
    private var welcome: NSWindow?
    private var poster: PosterWindow?
    private var queue: [Meeting] = []
    private var isPreview = false
    private var previousApp: NSRunningApplication?
    private var hornEnabled: Bool { UserDefaults.standard.object(forKey: "hornEnabled") as? Bool ?? true }
    private var expiry: Timer?
    private var parade: NSWindow?
    private var entrance: Task<Void, Never>?

    func applicationDidFinishLaunching(_ note: Notification) {
        if CommandLine.arguments.contains("--smoke-test") { Task { await smokeTest() }; return }
        status = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        status.button?.image = NSImage(systemSymbolName: "bird.fill", accessibilityDescription: "Meeting Goose")
        status.button?.toolTip = "Meeting Goose"
        let menu = NSMenu()
        menu.delegate = self
        status.menu = menu
        watch.onMeetings = { [weak self] in self?.deliver($0) }
        NSWorkspace.shared.notificationCenter.addObserver(self, selector: #selector(refresh), name: NSWorkspace.didWakeNotification, object: nil)
        NSWorkspace.shared.notificationCenter.addObserver(self, selector: #selector(refresh), name: NSWorkspace.sessionDidBecomeActiveNotification, object: nil)
        watch.start()
        if !watch.connected { showWelcome() }
    }

    @objc private func refresh() { watch.refresh() }
    func applicationDidBecomeActive(_ notification: Notification) {
        if status != nil { refresh() }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if poster == nil { showWelcome() }
        return false
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        func item(_ title: String, _ action: Selector? = nil, _ key: String = "") {
            let item = menu.addItem(withTitle: title, action: action, keyEquivalent: key)
            item.target = self
        }
        if watch.connected, let next = watch.next {
            item("Next at " + next.start.formatted(date: .omitted, time: .shortened) + " · " + next.title)
        } else { item(watch.connected ? "No meetings in the next 24 hours" : "Calendar access needed") }
        menu.addItem(.separator())
        item("Preview the honk", #selector(preview))
        item("Play horn sounds", #selector(toggleHorn))
        menu.items.last?.state = hornEnabled ? .on : .off
        item("Calendar connection…", #selector(showWelcome))
        menu.addItem(.separator())
        item("Quit Meeting Goose", #selector(quit), "q")
    }

    @objc private func toggleHorn() {
        UserDefaults.standard.set(!hornEnabled, forKey: "hornEnabled")
    }

    @objc private func quit() { NSApp.terminate(nil) }

    @objc private func showWelcome() {
        if welcome == nil {
            let view = Welcome(model: watch, preview: { [weak self] in self?.preview() })
            let window = NSWindow(contentViewController: NSHostingController(rootView: view))
            window.styleMask = [.titled, .closable, .miniaturizable]
            window.title = "Meeting Goose"
            window.isReleasedWhenClosed = false
            welcome = window
        }
        if let window = welcome, let area = MeetingDisplay.largest?.visibleFrame {
            window.setFrameOrigin(CGPoint(x: area.midX - window.frame.width / 2,
                                          y: area.midY - window.frame.height / 2))
        }
        NSApp.activate(ignoringOtherApps: true)
        welcome?.makeKeyAndOrderFront(nil)
    }

    @objc private func preview() {
        guard poster == nil else { return }
        isPreview = true
        queue = [.preview]
        present()
    }

    private func deliver(_ meetings: [Meeting]) {
        guard !meetings.isEmpty else { return }
        let shouldFly = isPreview || queue.isEmpty
        if isPreview { queue.removeAll() }
        isPreview = false
        queue += meetings
        present(animate: shouldFly)
    }

    private func present(animate: Bool = true, activate: Bool = true) {
        guard let meeting = queue.first,
              let screen = MeetingDisplay.largest else { return }
        welcome?.orderOut(nil)
        endParade()
        let window: PosterWindow
        if let poster { window = poster }
        else {
            previousApp = NSWorkspace.shared.frontmostApplication
            window = PosterWindow(contentRect: .zero, styleMask: [.borderless], backing: .buffered, defer: false)
            window.level = .popUpMenu
            window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
            window.isOpaque = false
            window.hasShadow = false
            window.backgroundColor = .clear
            window.isReleasedWhenClosed = false
            window.animationBehavior = .none
            window.escape = { [weak self] in self?.advance() }
            poster = window
        }
        let buttons = MeetingButtons(meeting: meeting, preview: isPreview, remaining: queue.count - 1,
                                     dismiss: { [weak self] in self?.advance() },
                                     snooze: { [weak self] in self?.snooze() },
                                     join: { [weak self] url in self?.join(url) ?? false })
        let host = NSHostingView(rootView: buttons)
        window.contentView = host
        let area = screen.visibleFrame
        let width = min(area.width - 16, meeting.meetURL == nil ? 740 : 910)
        let height: CGFloat = meeting.room == nil ? 158 : 208
        window.setFrame(CGRect(x: area.midX - width / 2, y: area.midY - height / 2,
                               width: width, height: height), display: true)
        expiry?.invalidate()
        if animate && !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion,
           let performance = Parade.perform(on: screen, sound: hornEnabled) {
            window.orderOut(nil)
            parade = performance
            entrance = Task { [weak self] in
                do { try await Task.sleep(for: .seconds(ParadeTrack.duration)) } catch { return }
                self?.parade?.orderOut(nil)
                self?.parade = nil
                self?.showButtons()
            }
        } else { showButtons(activate: activate) }
    }

    private func endParade() {
        entrance?.cancel()
        entrance = nil
        parade?.orderOut(nil)
        parade = nil
    }

    private func showButtons(activate: Bool = true) {
        if activate {
            NSApp.activate(ignoringOtherApps: true)
            poster?.makeKeyAndOrderFront(nil)
        } else { poster?.orderFrontRegardless() }
        let timeout = Timer(timeInterval: 60, repeats: false) { [weak self] _ in
            Task { @MainActor in self?.advance() }
        }
        RunLoop.main.add(timeout, forMode: .common)
        expiry = timeout
    }

    private func snooze(seconds: TimeInterval = 60) {
        guard let meeting = queue.first else { return }
        let demo = isPreview
        advance()
        Task { [weak self] in
            try? await Task.sleep(for: .seconds(seconds))
            guard let self, demo || meeting.end > Date() else { return }
            if demo { self.preview() } else { self.deliver([meeting]) }
        }
    }

    private func join(_ url: URL, open: (URL) -> Bool = NSWorkspace.shared.open) -> Bool {
        guard queue.first?.meetURL == url, open(url) else { return false }
        previousApp = nil
        advance(activateNext: false)
        return true
    }

    private func advance(activateNext: Bool = true) {
        endParade()
        expiry?.invalidate()
        guard !queue.isEmpty else { return }
        queue.removeFirst()
        if !queue.isEmpty { present(animate: false, activate: activateNext); return }
        poster?.orderOut(nil)
        poster = nil
        isPreview = false
        if NSApp.isActive, let previousApp, previousApp.processIdentifier != ProcessInfo.processInfo.processIdentifier {
            previousApp.activate(options: [])
        }
        previousApp = nil
    }

    // Exercise the real window and dismissal paths without opening the calendar.
    private func smokeTest() async {
        let suite = "MeetingGooseTest-" + UUID().uuidString
        let testDefaults = UserDefaults(suiteName: suite)!
        defer { testDefaults.removePersistentDomain(forName: suite) }
        let scheduler = CalendarWatch(defaults: testDefaults)
        let deadline = Date().addingTimeInterval(0.35)
        let start = deadline.addingTimeInterval(Schedule.leadTime)
        let fixture = Meeting(id: "rehearsal", title: "Test", start: start, end: start.addingTimeInterval(60), room: "The Lily Pad")
        var timerDelay: TimeInterval?
        showWelcome()
        guard let display = MeetingDisplay.largest else { preconditionFailure("Test requires a display") }
        precondition(welcome?.isVisible == true && welcome?.screen == display)
        scheduler.onMeetings = { meetings in
            precondition(meetings == [fixture])
            timerDelay = Date().timeIntervalSince(deadline)
            self.deliver(meetings)
            if let parade = self.parade {
                precondition(parade.screen == display)
                precondition(parade.frame == display.frame, "Parade did not cover the largest display")
            }
            precondition(self.welcome?.isVisible == false, "Scheduled alert left the setup window visible")
            let useDefaultReopen = self.applicationShouldHandleReopen(NSApp, hasVisibleWindows: false)
            precondition(!useDefaultReopen && self.welcome?.isVisible == false)
        }
        scheduler.schedule([fixture], refreshAt: start)
        let motion = !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
        var firstVisible: TimeInterval?
        var sawFirstToot = false
        while Date().timeIntervalSince(deadline) < ParadeTrack.duration + 3 {
            if let window = parade, let layer = window.contentView?.layer?.sublayers?.first?.presentation() {
                if layer.opacity > 0.5 && layer.position.x + layer.bounds.width*0.27 > 0 {
                    firstVisible = firstVisible ?? Date().timeIntervalSince(deadline)
                }
                let rect = layer.contentsRect
                let column = Int((rect.minX * CGFloat(Parade.columns)).rounded())
                let row = Parade.rows - 1 - Int((rect.minY * CGFloat(Parade.rows)).rounded())
                if abs(layer.position.x-window.frame.width/2) < 2,
                   (22...27).contains(row * Parade.columns + column) {
                    sawFirstToot = true
                }
            }
            if poster?.isVisible == true && parade == nil { break }
            try? await Task.sleep(for: .milliseconds(10))
        }
        precondition(timerDelay != nil && timerDelay! >= 0)
        if motion {
            print("Timer fired at +\(Int(timerDelay! * 1000)) ms; first visible pose at +\(Int((firstVisible ?? -1) * 1000)) ms.")
            precondition(firstVisible != nil && sawFirstToot)
        }
        precondition(parade == nil && poster?.isVisible == true && queue == [fixture])
        precondition(poster?.screen == display, "Meeting buttons opened on the wrong screen")
        precondition(welcome?.isVisible == false, "Showing the alert buttons reopened setup")
        precondition(poster?.isOpaque == false && poster?.hasShadow == false)
        advance()
        precondition(welcome?.isVisible == false, "Dismissing the alert reopened setup")
        _ = applicationShouldHandleReopen(NSApp, hasVisibleWindows: false)
        precondition(welcome?.isVisible == true)
        preview()
        precondition(isPreview && welcome?.isVisible == false)
        let now = Date()
        let room = URL(string: "https://meet.google.com/aaa-bbbb-ccc")!
        let events = ["First", "Second"].map {
            Meeting(id: $0, title: $0, start: now, end: now.addingTimeInterval(60), meetURL: $0 == "First" ? room : nil)
        }
        deliver(Schedule(events, now: now, delivered: [:]).due)
        precondition(queue == events && !isPreview)
        snooze(seconds: 0.1)
        precondition(queue == [events[1]] && poster?.isVisible == true)
        try? await Task.sleep(for: .seconds(0.25))
        precondition(queue == [events[1], events[0]])
        poster?.cancelOperation(nil)
        precondition(!join(room, open: { _ in false }) && queue == [events[0]])
        precondition(join(room, open: { $0 == room }))
        precondition(queue.isEmpty && poster == nil && parade == nil)
        print("Alert and buttons appeared on the largest of \(NSScreen.screens.count) displays. Setup stayed hidden through dismissal and reopened on request.")
        NSApp.terminate(nil)
    }
}
