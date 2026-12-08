import Foundation

let now = Date(timeIntervalSince1970: 10000)
func event(_ id: String, _ offset: Double, duration: Double = 1800) -> Meeting {
    let start = now.addingTimeInterval(offset)
    return Meeting(id: id, title: id, start: start, end: start.addingTimeInterval(duration))
}
let current = event("weekly", 60)
let concurrent = event("another", 60)
let next = event("weekly", 600)
let recent = event("woke", -120)
let input = [current, event("stale", -121), recent, event("ended", -5, duration: 5),
             concurrent, next, current]
let initial = Schedule(input, now: now, delivered: [:])
precondition(initial.due == [recent, concurrent, current])
precondition(initial.next == concurrent && initial.nextAlertDate == next.start.addingTimeInterval(-60))
let oneSecondEarly = Schedule([current], now: now.addingTimeInterval(-1), delivered: [:])
precondition(oneSecondEarly.due.isEmpty && oneSecondEarly.nextAlertDate == now)
let history = Dictionary(uniqueKeysWithValues: initial.due.map { ($0.occurrenceKey, $0.start.timeIntervalSince1970) })
precondition(Schedule(input, now: now, delivered: history).due.isEmpty)
precondition(Schedule(input, now: current.start, delivered: history).due.isEmpty)
precondition(Schedule(input, now: next.alertDate, delivered: history).due == [next])
precondition(Schedule([event("invalid", 60, duration: 0)], now: now, delivered: [:]).due.isEmpty)
precondition(Schedule([event("canceled", 0, duration: 0)], now: now, delivered: [:]).due.isEmpty)
print("One-minute alert boundary, wake grace, duplicate suppression, conflicts and recurrence passed.")

let room = URL(string: "https://meet.google.com/aaa-bbbb-ccc?authuser=1")!
let other = URL(string: "https://meet.google.com/ddd-eeee-fff")!
let agenda = URL(string: "https://example.invalid/agenda")!
precondition(MeetLink.find(url: room, location: other.absoluteString, notes: nil) == room)
precondition(MeetLink.find(url: agenda, location: "Video: \(room)", notes: other.absoluteString) == room)
precondition(MeetLink.find(url: nil, location: "Room 1", notes: "Agenda: \(agenda)\nJoin (\(room)).") == room)
precondition(MeetLink.find(url: nil, location: nil, notes: "<a href=\"\(room)\">Join call</a>") == room)
for text in ["https://example.invalid", "https://meet.google.com/", "https://meet.google.com.example.invalid/aaa-bbbb-ccc",
             "https://example.invalid/?redirect=\(room)", "https://meet.google.com/aaa-bbbb-ccc/extra"] {
    precondition(MeetLink.find(url: nil, location: nil, notes: text) == nil)
}
print("Meet room detection, field precedence, HTML invitations, and unrelated links passed.")
