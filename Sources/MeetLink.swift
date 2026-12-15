import Foundation

enum MeetLink {
    private static let links = try! NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue)

    static func find(url: URL?, location: String?, notes: String?) -> URL? {
        if let url, isMeeting(url) { return url }
        for field in [location, notes].compactMap({ $0 }) {
            let text = field.replacingOccurrences(of: "&amp;", with: "&")
            let range = NSRange(text.startIndex..., in: text)
            for match in links.matches(in: text, range: range) {
                if let url = match.url, isMeeting(url) { return url }
            }
        }
        return nil
    }

    static func roomName(bookings: [String], location: String?, structuredTitle: String?) -> String? {
        let rooms = bookings.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        if !rooms.isEmpty { return rooms.joined(separator: ", ") }

        for field in [location, structuredTitle].compactMap({ $0 }) {
            let range = NSRange(field.startIndex..., in: field)
            let text = links.stringByReplacingMatches(in: field, range: range, withTemplate: "")
            let name = text.split(whereSeparator: \.isWhitespace).joined(separator: " ")
                .trimmingCharacters(in: CharacterSet(charactersIn: " ,;|·–—-"))
            if name.isEmpty || ["google meet", "zoom", "microsoft teams", "online"].contains(name.lowercased()) {
                continue
            }
            return name
        }
        return nil
    }

    private static func isMeeting(_ url: URL) -> Bool {
        guard url.scheme?.lowercased() == "https", url.host?.lowercased() == "meet.google.com",
              url.user == nil, url.password == nil, url.port == nil || url.port == 443 else { return false }
        return url.path.range(of: #"^/[a-z]{3}-[a-z]{4}-[a-z]{3}/?$"#, options: .regularExpression) != nil
    }
}
