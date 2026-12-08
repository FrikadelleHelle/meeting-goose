# Meeting Goose

A goose in a party hat takes over your screen when a meeting starts. It has a brass trumpet, a calendar, and exactly one job.

![Meeting Goose announcing a fictional pond council meeting](Artwork/preview.png)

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

- At the start of a timed event, an illustrated poster fills the display under your pointer. Press Return, Escape, or **Got it, goose** to dismiss it. The poster also clears after a minute.
- Simultaneous events get their own cards. Dismissing one shows the next.
- All-day, free, canceled, and personally declined events are skipped. A timed event can trigger an alert even if it has no other guests.
- If the Mac wakes within two minutes of an event starting, you still get the alert while the event is in progress.
- Reduce Motion gives you a still poster. The trumpet is silent.

EventKit supplies the calendar data on your Mac. macOS calls its permission “Full Access.” Meeting Goose uses it to read events. Titles stay in memory. To suppress repeat alerts on restart, it stores a hash of each recent event identifier and start time alongside its timestamp in local preferences. The app has no network client or analytics.

## Check the build

After building, run these checks from the repository directory. The window check briefly opens and dismisses a real poster with fictional meetings. Neither check needs calendar permission.

```sh
xcrun swiftc Sources/Schedule.swift Tests/main.swift -o .build/schedule-check
.build/schedule-check
".build/Meeting Goose.app/Contents/MacOS/MeetingGoose" --smoke-test
```
