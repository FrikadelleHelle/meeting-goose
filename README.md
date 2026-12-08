# Meeting Goose

One minute before a meeting starts, a giant goose in a party hat flies across your desktop. Buttons appear to dismiss, snooze, or join the meeting.

![Twelve transparent animation frames of the goose flying with its brass trumpet](Artwork/goose-flight.png)

## Run it

On macOS 14 or later with the Swift 6 compiler and Xcode command line tools installed, run these commands from the repository directory.

```sh
./build.sh
mkdir -p ~/Applications
ditto ".build/Meeting Goose.app" ~/Applications/"Meeting Goose.app"
open ~/Applications/"Meeting Goose.app"
```

Choose **Preview the honk** for a dress rehearsal. Choose **Connect calendar** and allow calendar access to turn on real alerts. Meeting Goose uses the calendars available in Apple's Calendar app, including Google and Exchange accounts synced there. You can close the setup window. The bird in the menu bar shows your next meeting and lets you preview or quit.

Keep the app running for alerts. To start it when you sign in, add Meeting Goose to the login items in System Settings.

## When it honks

- The goose enters from the left on the display under your pointer. You can click through it while it flies. After 2.4 seconds the goose exits, leaving the meeting buttons over your desktop.
- The yellow button shows the meeting title and start time. Click it, press Return, or press Escape to dismiss. The pink button snoozes the alert for one minute while the event is in progress. The buttons clear after a minute if left alone.
- **Join Meet** opens the event’s Google Meet room in your default browser. It appears when the event URL, location, or notes contain a Meet room link. In the dress rehearsal, it opens the Google Meet homepage.
- Simultaneous events are queued. Dismissing one shows the next.
- All-day, free, canceled, and personally declined events are skipped. A timed event can trigger an alert even if it has no other guests.
- If the Mac wakes within two minutes of an event starting, you still get the alert while the event is in progress.
- Reduce Motion skips the flight and shows the buttons immediately. The trumpet is silent.

EventKit supplies the calendar data on your Mac. macOS calls its permission “Full Access.” Meeting Goose uses it to read events. Titles and meeting links stay in memory. To suppress repeat alerts on restart, it stores a hash of each recent event identifier and start time alongside its timestamp in local preferences. The app has no network client or analytics.

## Sprite sheet

The transparent PNG contains 12 frames in four columns and three rows. Each cell is 1200 × 720 pixels. Read left to right, then top to bottom. The build renders the sheet from the Swift drawing and bundles it into the app. Core Animation selects frames from the sheet while moving the goose across the screen.

## Check the build

After building, run these checks from the repository directory. The window check flies the goose across your screen, shows the buttons, and exercises snooze and dismissal with fictional meetings. Neither check needs calendar permission.

```sh
xcrun swiftc Sources/Schedule.swift Sources/MeetLink.swift Tests/main.swift -o .build/schedule-check
.build/schedule-check
".build/Meeting Goose.app/Contents/MacOS/MeetingGoose" --smoke-test
```
