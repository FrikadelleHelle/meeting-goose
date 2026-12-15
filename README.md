# Meeting Goose

A goose honks one minute before your meeting.

[Download for macOS 14+](../../releases/latest/download/Meeting-Goose.dmg) · [Voxel preview with sound](Artwork/demo.mp4)

![A goose marches in, toots twice, and reveals the Join Meet and Snooze buttons.](Artwork/demo.gif)

Drag Meeting Goose to Applications, open it, and choose **Connect calendar**. [First-open help](https://support.apple.com/en-us/102445)

<details>
<summary>Usage and build instructions</summary>

Meeting Goose uses the calendars available in Apple's Calendar app, including Google and Exchange accounts synced there. You can close the setup window. The bird in the menu bar shows your next meeting and lets you preview or quit.

Keep the app running for alerts. To start it when you sign in, add Meeting Goose to the login items in System Settings.

## When it honks

- The goose enters from the left on your largest connected display. You can click through the goose during its four-second performance. It fades after the second toot and the meeting buttons appear.
- The yellow button shows the meeting title, start time, and room when available. Click it, press Return, or press Escape to dismiss. The pink button snoozes the alert for one minute while the event is in progress. The buttons clear after a minute if left alone.
- **Join Meet** opens the event’s Google Meet room in your default browser. It appears when the event URL, location, or notes contain a Meet room link. In the dress rehearsal, it opens the Google Meet homepage.
- Simultaneous events are queued. Dismissing one shows the next.
- All-day, free, canceled, and personally declined events are skipped. A timed event can trigger an alert even if it has no other guests.
- If the Mac wakes within two minutes of an event starting, you still get the alert while the event is in progress.
- Turn off **Play horn sounds** in the bird menu for a silent performance. With Reduce Motion enabled, the buttons appear immediately and the horn stays quiet.

EventKit supplies the calendar data on your Mac. macOS calls its permission “Full Access.” Meeting Goose uses it to read events. Titles, rooms, and meeting links stay in memory. To suppress repeat alerts on restart, it stores a hash of each recent event identifier and start time alongside its timestamp in local preferences. The app has no network client or analytics.

## Sprite sheet

The [voxel rig](Artwork/voxel-goose-rig/rig.json) has seven hinged parts. The app plays a [36-frame sprite sheet](Artwork/goose-parade.png) baked from the rig. Each cell is 420 × 310 pixels.

## Build from source

With the Swift 6 compiler and Xcode command line tools installed, run `./build.sh` for a native build or `./build.sh --dmg` for a universal disk image. The latter writes `.build/distribution/Meeting-Goose.dmg`.

## Check the build

After building, run these checks from the repository directory. The window check plays the goose’s entrance, shows the buttons, and exercises snooze and dismissal with fictional meetings. Neither check needs calendar permission.

```sh
xcrun swiftc Sources/Schedule.swift Sources/MeetLink.swift Sources/March.swift Sources/MeetingDisplay.swift Tests/main.swift -o .build/schedule-check
.build/schedule-check
xcrun swiftc Sources/Parade.swift Sources/March.swift Tests/ParadeFrames.swift -o .build/pose-check
.build/pose-check
".build/Meeting Goose.app/Contents/MacOS/MeetingGoose" --smoke-test
```

</details>
