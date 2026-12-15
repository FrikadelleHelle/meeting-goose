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

struct MeetingButtons: View {
    let meeting: Meeting
    let preview: Bool
    let remaining: Int
    let dismiss: () -> Void
    let snooze: () -> Void
    let join: (URL) -> Bool
    @State private var openFailed = false

    var body: some View {
        HStack(spacing: 12) {
            Button(action: dismiss) {
                VStack(alignment: .leading, spacing: 5) {
                    LabelType((preview ? "Rehearsal · " : "") + "Meeting at " + meeting.start.formatted(date: .omitted, time: .shortened))
                    Text(meeting.title)
                        .font(.custom("Georgia-BoldItalic", fixedSize: 32))
                        .multilineTextAlignment(.leading).lineLimit(2).minimumScaleFactor(0.65)
                    if let room = meeting.room {
                        Label(room, systemImage: "mappin.and.ellipse")
                            .font(.system(size: 20, weight: .semibold, design: .rounded))
                            .multilineTextAlignment(.leading)
                            .lineLimit(2)
                            .minimumScaleFactor(0.8)
                            .help(room)
                    }
                    Text(remaining > 0 ? "Next meeting (\(remaining))  →" : "Got it, goose  ↵")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                }
                .padding(.horizontal, 22)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            }
            .buttonStyle(FlightButton(color: Ink.yellow))
            .keyboardShortcut(.defaultAction)
            if let url = meeting.meetURL {
                Button {
                    openFailed = !join(url)
                } label: {
                    VStack(spacing: 5) {
                        Image(systemName: "video.fill").font(.system(size: 25, weight: .bold))
                        Text(openFailed ? "Try again" : "Join Meet").font(.custom("Georgia-BoldItalic", fixedSize: 25))
                        Text(openFailed ? "Couldn’t open link" : (preview ? "Meet homepage" : "Google Meet")).font(.system(size: 15, weight: .bold, design: .rounded))
                    }.frame(width: 156).frame(maxHeight: .infinity)
                }
                .buttonStyle(FlightButton(color: Ink.cream))
                .help(url.absoluteString)
            }
            Button(action: snooze) {
                VStack(spacing: 5) {
                    Image(systemName: "clock.arrow.circlepath").font(.system(size: 25, weight: .bold))
                    Text("Snooze").font(.custom("Georgia-BoldItalic", fixedSize: 25))
                    Text("1 minute").font(.system(size: 15, weight: .bold, design: .rounded))
                }.frame(width: 145).frame(maxHeight: .infinity)
            }
            .buttonStyle(FlightButton(color: Ink.pink))
        }
        .padding(4)
    }
}

private struct FlightButton: ButtonStyle {
    let color: Color
    func makeBody(configuration: Configuration) -> some View {
        let shape = RoundedRectangle(cornerRadius: 22)
        configuration.label
            .foregroundStyle(Ink.night)
            .background(shape.fill(color))
            .overlay(shape.strokeBorder(Ink.night, lineWidth: 3))
            .contentShape(shape)
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

struct Welcome: View {
    @ObservedObject var model: CalendarWatch
    let preview: () -> Void
    var body: some View {
        VStack(spacing: 0) {
            Herald().frame(width: 242, height: 151).accessibilityHidden(true)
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
        }.frame(width: 480, height: 342).background(Ink.cream)
    }
}
