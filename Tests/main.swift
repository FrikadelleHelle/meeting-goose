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

precondition(MeetLink.roomName(bookings: ["  The Nest  "], location: "Office", structuredTitle: nil) == "The Nest")
precondition(MeetLink.roomName(bookings: [], location: "  Room 1 · \(room)", structuredTitle: nil) == "Room 1")
precondition(MeetLink.roomName(bookings: [], location: room.absoluteString, structuredTitle: nil) == nil)
precondition(MeetLink.roomName(bookings: [], location: "Google Meet · \(room)", structuredTitle: nil) == nil)
precondition(MeetLink.roomName(bookings: [], location: " ", structuredTitle: "The Pier") == "The Pier")
precondition(MeetLink.roomName(bookings: [], location: nil, structuredTitle: nil) == nil)
print("Room bookings, hybrid locations, structured locations, and remote-only meetings passed.")

for stage in [CGSize(width: 580, height: 300), CGSize(width: 1280, height: 800),
              CGSize(width: 3440, height: 1440), CGSize(width: 900, height: 1200)] {
    let track = ParadeTrack(stage: stage)
    let scale = track.width / Gait.drawingWidth
    precondition(track.centers[0] < 0 && track.centers[0] + track.width * 0.27 > 0)
    precondition(track.centers[track.walkFrames] == stage.width/2)
    for far in [false, true] {
        let feet = track.poses.prefix(track.walkFrames).map { Gait.foot(frame: $0, far: far) }
        for i in 1..<feet.count {
            let from = track.centers[i-1] + feet[i-1].offset * scale
            let to = track.centers[i] + feet[i].offset * scale
            if feet[i-1].lift == 0 && feet[i].lift == 0 {
                precondition(abs(to-from) < 0.00001, "The planted foot slid across the desktop")
            } else {
                precondition(to > from, "The airborne foot stepped backward")
            }
        }
    }
}
print("Both planted feet hold still through each stride across four display shapes.")


let laptop = (panel: CGSize(width: 302, height: 196), desktop: CGSize(width: 1800, height: 1169))
let largePanel = (panel: CGSize(width: 800, height: 330), desktop: CGSize(width: 1440, height: 900))
precondition(MeetingDisplay.largestIndex(in: [laptop, largePanel]) == 1)
precondition(MeetingDisplay.largestIndex(in: [largePanel, laptop]) == 0)
precondition(MeetingDisplay.largestIndex(in: [laptop, laptop]) == 0)
precondition(MeetingDisplay.largestIndex(in: [laptop, (.zero, CGSize(width: 3440, height: 1440))]) == 1)
precondition(MeetingDisplay.largestIndex(in: [laptop]) == 0)
precondition(MeetingDisplay.largestIndex(in: []) == nil)
print("Display selection passed for scaled, tied, unknown-size, single, and disconnected displays.")
