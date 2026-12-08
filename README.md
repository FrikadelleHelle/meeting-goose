# Meeting Goose

One minute before a meeting starts, a giant goose in a party hat marches onto your desktop, turns to face you, and plays two notes on its horn. Buttons appear to dismiss, snooze, or join the meeting.

[Watch the 15-second demo](../../releases/latest/download/Meeting-Goose-Demo.mp4)

## Install on your Mac

[Download Meeting Goose for macOS](../../releases/latest/download/Meeting-Goose.dmg). The same download runs on Apple silicon and Intel Macs with macOS 14 or later.

1. Open **Meeting-Goose.dmg** and drag **Meeting Goose** onto **Applications**.
2. Open **Meeting Goose** from Applications.
3. Choose **Connect calendar** and allow calendar access. To try the goose first, choose **Preview the honk**.

This release is signed with an Apple Developer ID. Apple notarization is pending. If macOS blocks the first launch, follow [Apple’s first-open instructions](https://support.apple.com/en-us/102445). A managed work Mac may require approval from IT.

![The goose walks in, turns toward you, and raises its wings for a two-note fanfare](Artwork/goose-parade.gif)

Meeting Goose uses the calendars available in Apple's Calendar app, including Google and Exchange accounts synced there. You can close the setup window. The bird in the menu bar shows your next meeting and lets you preview or quit.

Keep the app running for alerts. To start it when you sign in, add Meeting Goose to the login items in System Settings.

## When it honks

- The goose enters from the left on the display under your pointer. You can click through the goose during its four-second performance. It fades after the second toot and the meeting buttons appear.
- The yellow button shows the meeting title and start time. Click it, press Return, or press Escape to dismiss. The pink button snoozes the alert for one minute while the event is in progress. The buttons clear after a minute if left alone.
- **Join Meet** opens the event’s Google Meet room in your default browser. It appears when the event URL, location, or notes contain a Meet room link. In the dress rehearsal, it opens the Google Meet homepage.
- Simultaneous events are queued. Dismissing one shows the next.
- All-day, free, canceled, and personally declined events are skipped. A timed event can trigger an alert even if it has no other guests.
- If the Mac wakes within two minutes of an event starting, you still get the alert while the event is in progress.
- Turn off **Play horn sounds** in the bird menu for a silent performance. With Reduce Motion enabled, the buttons appear immediately and the horn stays quiet.

EventKit supplies the calendar data on your Mac. macOS calls its permission “Full Access.” Meeting Goose uses it to read events. Titles and meeting links stay in memory. To suppress repeat alerts on restart, it stores a hash of each recent event identifier and start time alongside its timestamp in local preferences. The app has no network client or analytics.

## Sprite sheet

The [transparent sprite sheet](Artwork/goose-parade.png) has 36 cells, each 840 × 620 pixels, in six columns and six rows. Read left to right, then top to bottom. Frames 0–11 form one walking cycle, 12–19 turn the goose toward the viewer, and 20–35 show the two horn blasts. The Swift build draws the poses and synthesizes both brass notes. Each planted foot stays in place as the body advances. The step count adapts to the display width.

## Build from source

With the Swift 6 compiler and Xcode command line tools installed, run `./build.sh` for a native build or `./build.sh --dmg` for a universal disk image. The latter writes `.build/distribution/Meeting-Goose.dmg`.

## Check the build

After building, run these checks from the repository directory. The window check plays the goose’s entrance, shows the buttons, and exercises snooze and dismissal with fictional meetings. Neither check needs calendar permission.

```sh
xcrun swiftc Sources/Schedule.swift Sources/MeetLink.swift Sources/March.swift Tests/main.swift -o .build/schedule-check
.build/schedule-check
".build/Meeting Goose.app/Contents/MacOS/MeetingGoose" --smoke-test
```
