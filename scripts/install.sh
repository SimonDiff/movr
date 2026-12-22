#!/bin/bash
# Builds Movr, installs it in /Applications and adds "Move to…" to Finder.
set -euo pipefail
cd "$(dirname "$0")/.."

app="/Applications/Movr.app"
old_app="$HOME/Applications/Movr.app"  # where earlier versions were installed
lsregister="/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister"

swift build -c release --product Movr
binary="$(swift build -c release --show-bin-path)/Movr"

pkill -x Movr || true
if [ -d "$old_app" ]; then
    "$lsregister" -u "$old_app" || true
    rm -rf "$old_app"
fi
rm -rf "$app"
mkdir -p "$app/Contents/MacOS"
cp "$binary" "$app/Contents/MacOS/Movr"
cp Resources/Info.plist "$app/Contents/Info.plist"
codesign --force --sign - "$app"

# Tell macOS about the app, then refresh the list of services.
"$lsregister" -f "$app"

# Switch the item on explicitly for the right-click menu, in case macOS leaves it off.
# A choice already made in System Settings is kept.
service="com.simondiff.movr - $(plutil -extract NSServices.0.NSMenuItem.default raw Resources/Info.plist) - moveTo"
if ! defaults export pbs - | grep -F "<key>$service</key>" >/dev/null; then
    defaults write pbs NSServicesStatus -dict-add "$service" \
        '<dict><key>presentation_modes</key><dict><key>ContextMenu</key><true/><key>ServicesMenu</key><true/></dict></dict>'
fi
/System/Library/CoreServices/pbs -update

echo "Installed $app"
echo "Right-click a file in Finder and look for \"Move to…\" near the bottom of the menu."
