#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
app=".build/Meeting Goose.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp Info.plist "$app/Contents/"
arch="$(uname -m)"
xcrun swiftc -swift-version 6 -O -target "${arch}-apple-macosx14.0" Sources/*.swift -o "$app/Contents/MacOS/MeetingGoose"
"$app/Contents/MacOS/MeetingGoose" --artwork .build
cp .build/goose-parade.png .build/toot-toot.wav "$app/Contents/Resources/"
iconutil -c icns .build/Goose.iconset -o "$app/Contents/Resources/Goose.icns"
rm -f "$app/Contents/Resources/goose-flight.png"
codesign --force --sign - "$app"
echo "Built $app"
