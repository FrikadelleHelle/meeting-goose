import Foundation

let now = Date(timeIntervalSince1970: 10000)
func event(_ id: String, _ offset: Double, duration: Double = 1800) -> Meeting {
    let start = now.addingTimeInterval(offset)
    return Meeting(id: id, title: id, start: start, end: start.addingTimeInterval(duration))
}
let current = event("weekly", 0)
let concurrent = event("another", 0)
let next = event("weekly", 600)
let recent = event("woke", -120)
let input = [current, event("stale", -121), recent, event("ended", -5, duration: 5),
             concurrent, next, current]
let initial = Schedule(input, now: now, delivered: [:])
precondition(initial.due == [recent, concurrent, current])
precondition(initial.next == next)
let history = Dictionary(uniqueKeysWithValues: initial.due.map { ($0.occurrenceKey, $0.start.timeIntervalSince1970) })
precondition(Schedule(input, now: now, delivered: history).due.isEmpty)
precondition(Schedule(input, now: next.start, delivered: history).due == [next])
precondition(Schedule([event("canceled", 0, duration: 0)], now: now, delivered: [:]).due.isEmpty)
print("Meeting timing, wake grace, duplicate suppression, conflicts and recurrence passed.")
