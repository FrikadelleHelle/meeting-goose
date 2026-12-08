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
    private var expiry: Timer?

    func applicationDidFinishLaunching(_ note: Notification) {
        if CommandLine.arguments.contains("--smoke-test") { smokeTest(); return }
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
        return true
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
        item("Calendar connection…", #selector(showWelcome))
        menu.addItem(.separator())
        item("Quit Meeting Goose", #selector(quit), "q")
    }

    @objc private func quit() { NSApp.terminate(nil) }

    @objc private func showWelcome() {
        if welcome == nil {
            let view = Welcome(model: watch, preview: { [weak self] in self?.preview() })
            let window = NSWindow(contentViewController: NSHostingController(rootView: view))
            window.styleMask = [.titled, .closable, .miniaturizable]
            window.title = "Meeting Goose"
            window.isReleasedWhenClosed = false
            window.center()
            welcome = window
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
        if isPreview { queue.removeAll() }
        isPreview = false
        queue += meetings
        present()
    }

    private func present() {
        guard let meeting = queue.first,
              let screen = NSScreen.screens.first(where: { $0.frame.contains(NSEvent.mouseLocation) }) ?? NSScreen.main else { return }
        let window: PosterWindow
        if let poster { window = poster }
        else {
            previousApp = NSWorkspace.shared.frontmostApplication
            window = PosterWindow(contentRect: screen.frame, styleMask: [.borderless], backing: .buffered, defer: false)
            window.level = .popUpMenu
            window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
            window.isReleasedWhenClosed = false
            window.animationBehavior = .none
            window.escape = { [weak self] in self?.advance() }
            poster = window
        }
        window.contentView = NSHostingView(rootView: LivePoster(meeting: meeting, preview: isPreview, remaining: queue.count - 1, dismiss: { [weak self] in self?.advance() }))
        window.setFrame(screen.frame, display: true)
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
        expiry?.invalidate()
        let timeout = Timer(timeInterval: 60, repeats: false) { [weak self] _ in
            Task { @MainActor in self?.advance() }
        }
        RunLoop.main.add(timeout, forMode: .common)
        expiry = timeout
    }

    private func advance() {
        expiry?.invalidate()
        guard !queue.isEmpty else { return }
        queue.removeFirst()
        if !queue.isEmpty { present(); return }
        poster?.orderOut(nil)
        poster = nil
        isPreview = false
        if NSApp.isActive, let previousApp, previousApp.processIdentifier != ProcessInfo.processInfo.processIdentifier {
            previousApp.activate(options: [])
        }
        previousApp = nil
    }

    // Exercise the real window and dismissal paths without opening the calendar.
    private func smokeTest() {
        preview()
        precondition(poster?.isVisible == true && isPreview)
        let now = Date()
        let events = ["First", "Second"].map {
            Meeting(id: $0, title: $0, start: now, end: now.addingTimeInterval(60))
        }
        deliver(Schedule(events, now: now, delivered: [:]).due)
        precondition(queue == events && !isPreview)
        poster?.cancelOperation(nil)
        precondition(queue.count == 1 && poster?.isVisible == true)
        poster?.cancelOperation(nil)
        precondition(queue.isEmpty && poster == nil)
        print("Preview, scheduled delivery, simultaneous meetings and dismissal passed.")
        NSApp.terminate(nil)
    }
}
