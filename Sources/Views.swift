import SwiftUI

struct LabelType: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View {
        Text(text.uppercased())
            .font(.system(size: 12, weight: .bold, design: .monospaced)).tracking(1.6)
    }
}

struct TicketButton: ButtonStyle {
    var dark = false
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .bold, design: .rounded))
            .padding(.horizontal, 22).padding(.vertical, 11)
            .foregroundStyle(dark ? Ink.cream : Ink.night)
            .background(dark ? Ink.night : Ink.yellow, in: Capsule())
            .opacity(configuration.isPressed ? 0.72 : 1)
            .contentShape(Capsule())
    }
}

struct AlertPoster: View {
    let meeting: Meeting
    let preview: Bool
    let remaining: Int
    let elapsed: Double
    let dismiss: () -> Void

    var body: some View {
        GeometryReader { geo in
            let h = geo.size.height
            let w = geo.size.width
            let unit = min(1.28, h / 740, w / 660)
            ZStack {
                Broadside(elapsed: elapsed)
                VStack(spacing: 0) {
                    HStack {
                        LabelType("Meeting Goose")
                        Spacer()
                        LabelType(preview ? "Dress rehearsal" : "Meeting alert")
                    }
                    .foregroundStyle(Ink.cream).padding(.horizontal, 5)
                    Rectangle().fill(Ink.cream.opacity(0.55)).frame(height: 1).padding(.top, 10)
                    Spacer(minLength: 4)
                    GooseMedallion()
                        .frame(width: 350 * unit, height: 194 * unit)
                        .rotationEffect(.degrees(sin(elapsed * 12) * max(0, 1 - elapsed) * 5))
                    Text("Honk!")
                        .font(.custom("Georgia-BoldItalic", fixedSize: 136 * unit))
                        .tracking(-9 * unit)
                        .foregroundStyle(Ink.cream).shadow(color: Ink.night, radius: 0, x: 4, y: 6)
                        .padding(.top, -24 * unit)
                    VStack(spacing: 13 * unit) {
                        LabelType("Your meeting has started")
                        Text(meeting.title)
                            .font(.custom("Georgia-Bold", fixedSize: 34 * unit))
                            .multilineTextAlignment(.center).lineLimit(3).minimumScaleFactor(0.52)
                            .fixedSize(horizontal: false, vertical: true)
                        if !preview {
                            Text(meeting.start.formatted(date: .omitted, time: .shortened) + " – " + meeting.end.formatted(date: .omitted, time: .shortened))
                                .font(.system(size: 15, weight: .medium, design: .monospaced))
                        }
                        Button(remaining > 0 ? "Next meeting (\(remaining))  →" : "Got it, goose") { dismiss() }
                            .buttonStyle(TicketButton(dark: true)).keyboardShortcut(.defaultAction)
                    }
                    .foregroundStyle(Ink.night)
                    .padding(.horizontal, 28 * unit).padding(.vertical, 23 * unit)
                    .frame(maxWidth: min(w - 64, 565 * unit))
                    .background {
                        RoundedRectangle(cornerRadius: 8).fill(Ink.night).offset(x: 5, y: 6)
                        RoundedRectangle(cornerRadius: 8).fill(Ink.cream)
                    }
                    .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Ink.night, lineWidth: 3))
                    Spacer(minLength: 8)
                    Text("esc to dismiss").font(.system(size: 12, design: .monospaced)).foregroundStyle(Ink.cream)
                }.padding(max(16, 29 * unit))
            }
        }
        .ignoresSafeArea()
    }
}

struct LivePoster: View {
    let meeting: Meeting
    let preview: Bool
    let remaining: Int
    let dismiss: () -> Void
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    @State private var start = Date()
    var body: some View {
        // The schedule runs out after the burst. The waiting poster has no frame loop.
        let frames = reduceMotion ? [start] : (0...48).map { start.addingTimeInterval(Double($0) / 30) }
        TimelineView(.explicit(frames)) { frame in
            AlertPoster(meeting: meeting, preview: preview, remaining: remaining,
                        elapsed: reduceMotion ? 2 : frame.date.timeIntervalSince(start), dismiss: dismiss)
        }
    }
}

struct Welcome: View {
    @ObservedObject var model: CalendarWatch
    let preview: () -> Void
    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Broadside(elapsed: 2)
                GooseMedallion().frame(width: 242, height: 151)
            }.frame(height: 162).accessibilityHidden(true)
            VStack(spacing: 13) {
                Text("Meeting Goose").font(.custom("Georgia-BoldItalic", fixedSize: 38))
                Text(model.message)
                    .font(.system(size: 15)).multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 14) {
                    if !model.connected {
                        Button(model.accessButton, action: model.connect)
                            .buttonStyle(TicketButton(dark: true))
                    }
                    Button("Preview the honk", action: preview).buttonStyle(TicketButton())
                }
            }
            .padding(22).frame(maxWidth: .infinity, maxHeight: .infinity)
            .foregroundStyle(Ink.night).background(Ink.cream)
        }.frame(width: 480, height: 342)
    }
}
