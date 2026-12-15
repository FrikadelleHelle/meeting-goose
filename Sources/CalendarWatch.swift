import AppKit
import EventKit
import SwiftUI

@MainActor
final class CalendarWatch: ObservableObject {
    private let store = EKEventStore()
    private var timer: Timer?
    private var token: NSObjectProtocol?
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) { self.defaults = defaults }
    private let historyKey = "recentOccurrences"
    @Published private(set) var access = EKEventStore.authorizationStatus(for: .event)
    @Published private(set) var next: Meeting?
    @Published private var error: String?
    var onMeetings: ([Meeting]) -> Void = { _ in }

    var connected: Bool { access == .fullAccess }
    var accessButton: String {
        access == .notDetermined || access == .writeOnly ? "Connect calendar" : "Calendar settings"
    }
    var message: String {
        if let error { return error }
        if connected { return "The goose is on duty. Look for the bird in your menu bar." }
        if access == .denied || access == .restricted {
            return "Allow Meeting Goose in System Settings under Privacy & Security → Calendars."
        }
        return "Give the goose access to Apple Calendar and it will announce each meeting one minute before it starts."
    }

    func start() {
        token = NotificationCenter.default.addObserver(forName: .EKEventStoreChanged, object: store, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.refresh() }
        }
        refresh()
    }

    func connect() {
        if access == .denied || access == .restricted {
            if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Calendars") {
                NSWorkspace.shared.open(url)
            }
        } else {
            Task {
                do {
                    _ = try await store.requestFullAccessToEvents()
                    error = nil
                } catch { self.error = error.localizedDescription }
                refresh()
            }
        }
    }

    func refresh() {
        timer?.invalidate()
        let current = EKEventStore.authorizationStatus(for: .event)
        if current == .fullAccess && access != .fullAccess { store.reset() }
        access = current
        let now = Date()
        let from = now.addingTimeInterval(-Schedule.grace)
        var events: [Meeting] = []
        if connected {
            let predicate = store.predicateForEvents(withStart: from, end: now.addingTimeInterval(86400), calendars: nil)
            events = store.events(matching: predicate).compactMap { event -> Meeting? in
                guard !event.isAllDay, event.status != .canceled, event.availability != .free,
                      event.attendees?.contains(where: { $0.isCurrentUser && $0.participantStatus == .declined }) != true,
                      let start = event.startDate, let end = event.endDate else { return nil }
                let bookings = (event.attendees ?? []).compactMap { attendee -> String? in
                    guard attendee.participantType == .room, attendee.participantStatus != .declined else { return nil }
                    return attendee.name
                }
                return Meeting(id: event.calendarItemIdentifier, title: event.title ?? "Calendar event",
                               start: start, end: end,
                               meetURL: MeetLink.find(url: event.url, location: event.location, notes: event.notes),
                               room: MeetLink.roomName(bookings: bookings, location: event.location,
                                                       structuredTitle: event.structuredLocation?.title))
            }
        }
        schedule(events, refreshAt: now.addingTimeInterval(300))
    }

    // EventKit changes and wake notifications replace this snapshot. At an alert
    // deadline the timer can show it immediately without another calendar query.
    func schedule(_ events: [Meeting], refreshAt: Date) {
        timer?.invalidate()
        let now = Date()
        let cutoff = now.addingTimeInterval(-Schedule.grace).timeIntervalSince1970
        var history = (defaults.dictionary(forKey: historyKey) as? [String: Double] ?? [:])
            .filter { $0.value >= cutoff }
        let plan = Schedule(events, now: now, delivered: history)
        next = plan.next
        for event in plan.due { history[event.occurrenceKey] = event.start.timeIntervalSince1970 }
        if !history.isEmpty || defaults.object(forKey: historyKey) != nil { defaults.set(history, forKey: historyKey) }
        let deadline = [plan.nextAlertDate, next?.start, refreshAt].compactMap { $0 }.min()!
        let alarm = Timer(fire: deadline, interval: 0, repeats: false) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                if deadline >= refreshAt || EKEventStore.authorizationStatus(for: .event) != self.access {
                    self.refresh()
                } else {
                    self.schedule(events, refreshAt: refreshAt)
                }
            }
        }
        RunLoop.main.add(alarm, forMode: .common)
        timer = alarm
        if !plan.due.isEmpty { onMeetings(plan.due) }
    }
}
