#!/bin/bash
# Builds Movr, installs it in ~/Applications and adds "Move to…" to Finder.
set -euo pipefail
cd "$(dirname "$0")/.."

app="$HOME/Applications/Movr.app"

swift build -c release --product Movr
binary="$(swift build -c release --show-bin-path)/Movr"

pkill -x Movr || true
rm -rf "$app"
mkdir -p "$app/Contents/MacOS"
cp "$binary" "$app/Contents/MacOS/Movr"
cp Resources/Info.plist "$app/Contents/Info.plist"
codesign --force --sign - "$app"

# Tell macOS about the app, then refresh the list of services.
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$app"
/System/Library/CoreServices/pbs -update

echo "Installed $app"
echo "Right-click a file in Finder and look for \"Move to…\", in the menu or under Services."
