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

    private static func isMeeting(_ url: URL) -> Bool {
        guard url.scheme?.lowercased() == "https", url.host?.lowercased() == "meet.google.com",
              url.user == nil, url.password == nil, url.port == nil || url.port == 443 else { return false }
        return url.path.range(of: #"^/[a-z]{3}-[a-z]{4}-[a-z]{3}/?$"#, options: .regularExpression) != nil
    }
}
