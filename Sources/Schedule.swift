import Foundation
import CryptoKit

struct Meeting: Equatable {
    let id: String
    let title: String
    let start: Date
    let end: Date

    static let preview = Meeting(id: "demo", title: "Emergency meeting of the pond council",
                                 start: Date(), end: Date().addingTimeInterval(1800))

    var occurrenceKey: String {
        let value = "\(id)|\(start.timeIntervalSince1970)"
        return SHA256.hash(data: Data(value.utf8)).map { String(format: "%02x", $0) }.joined()
    }
}

struct Schedule {
    static let grace: TimeInterval = 120
    let due: [Meeting]
    let next: Meeting?

    init(_ events: [Meeting], now: Date, delivered: [String: Double]) {
        let sorted = events.sorted { ($0.start, $0.title, $0.id) < ($1.start, $1.title, $1.id) }
        var seen = Set(delivered.keys)
        due = sorted.filter {
            $0.start <= now && $0.start >= now.addingTimeInterval(-Self.grace)
                && $0.end > now && seen.insert($0.occurrenceKey).inserted
        }
        next = sorted.first { $0.start > now && $0.end > $0.start }
    }
}
