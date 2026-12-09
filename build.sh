#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

out=.build
case "${1:-}" in
    --dmg) out=.build/distribution ;;
    "") ;;
    *) echo "Usage: $0 [--dmg]" >&2; exit 2 ;;
esac
app="$out/Meeting Goose.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp Info.plist "$app/Contents/"

compile() {
    xcrun swiftc -swift-version 6 -O -file-prefix-map "$PWD=." \
        -target "$1-apple-macosx14.0" Sources/*.swift -o "$2"
}

exe="$app/Contents/MacOS/MeetingGoose"
if [[ ${1:-} == --dmg ]]; then
    for arch in arm64 x86_64; do
        compile "$arch" "$out/MeetingGoose-$arch"
    done
    xcrun lipo -create "$out/MeetingGoose-arm64" "$out/MeetingGoose-x86_64" -output "$exe"
else
    compile "$(uname -m)" "$exe"
fi

cp Artwork/goose-parade.png "$app/Contents/Resources/"
"$exe" --artwork "$out"
cp "$out/toot-toot.wav" "$app/Contents/Resources/"
iconutil -c icns "$out/Goose.iconset" -o "$app/Contents/Resources/Goose.icns"
rm -f "$app/Contents/Resources/goose-flight.png"
if [[ ${1:-} == --dmg && -n ${GOOSE_SIGNING_IDENTITY:-} ]]; then
    codesign --force --options runtime --timestamp --entitlements Calendar.entitlements \
        --sign "$GOOSE_SIGNING_IDENTITY" "$app"
else
    codesign --force --sign - "$app"
fi
codesign --verify --strict --all-architectures "$app"
echo "Built $app"

if [[ ${1:-} == --dmg ]]; then
    stage="$(mktemp -d "$out/image.XXXXXXXX")"
    trap 'rm -rf "$stage"' EXIT
    ditto --norsrc --noextattr "$app" "$stage/Meeting Goose.app"
    ln -s /Applications "$stage/Applications"
    hdiutil create -quiet -ov -format UDZO -fs HFS+ -volname "Meeting Goose" \
        -srcfolder "$stage" "$out/Meeting-Goose.dmg"
    if [[ -n ${GOOSE_SIGNING_IDENTITY:-} ]]; then
        codesign --force --timestamp --sign "$GOOSE_SIGNING_IDENTITY" "$out/Meeting-Goose.dmg"
    fi
    hdiutil verify "$out/Meeting-Goose.dmg"
    echo "Packaged $out/Meeting-Goose.dmg"
fi
