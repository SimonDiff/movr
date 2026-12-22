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

# Switch the item on explicitly for the right-click menu, in case macOS leaves it off.
# A choice already made in System Settings is kept.
if ! defaults read pbs NSServicesStatus 2>/dev/null | grep '"com.simondiff.movr - ' >/dev/null; then
    defaults write pbs NSServicesStatus -dict-add 'com.simondiff.movr - Move to… - moveTo' \
        '<dict><key>presentation_modes</key><dict><key>ContextMenu</key><true/><key>ServicesMenu</key><true/></dict></dict>'
fi
/System/Library/CoreServices/pbs -update

echo "Installed $app"
echo "Right-click a file in Finder and look for \"Move to…\" near the bottom of the menu."
