#!/bin/bash
# Builds Movr, installs it in /Applications and adds "Move to…" to Finder.
set -euo pipefail
cd "$(dirname "$0")/.."

app="/Applications/Movr.app"
old_app="$HOME/Applications/Movr.app"  # where earlier versions were installed
lsregister="/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister"

swift build -c release
built="$(swift build -c release --show-bin-path)"

pkill -x Movr || true
if [ -d "$old_app" ]; then
    "$lsregister" -u "$old_app" || true
    rm -rf "$old_app"
fi
rm -rf "$app"

# bundle <path> <executable> <Info.plist>
bundle() {
    mkdir -p "$1/Contents/MacOS" "$1/Contents/Resources"
    cp "$built/$2" "$1/Contents/MacOS/$2"
    cp "Resources/$3" "$1/Contents/Info.plist"
    cp Resources/Movr.icns "$1/Contents/Resources/Movr.icns"
}
quick_action="$app/Contents/PlugIns/MovrQuickAction.appex"
toolbar_button="$app/Contents/Helpers/Move to….app"
bundle "$app" Movr Info.plist
bundle "$quick_action" MovrQuickAction QuickAction-Info.plist
cp Resources/QuickActionIcon*.png "$quick_action/Contents/Resources/"
bundle "$toolbar_button" MovrToolbarButton ToolbarButton-Info.plist

# Sign from the inside out. macOS only loads extensions that are sandboxed.
codesign --force --sign - --entitlements Resources/QuickAction.entitlements "$quick_action"
codesign --force --sign - "$toolbar_button"
codesign --force --sign - "$app"

# Tell macOS about the app and its Preview pane button.
"$lsregister" -f "$app"
pluginkit -a "$quick_action"
# Switch the button on, unless it was already switched on or off in System Settings.
case "$(pluginkit -m -i com.simondiff.movr.quickaction)" in
    [+-]*) ;;
    *) pluginkit -e use -i com.simondiff.movr.quickaction ;;
esac

# Set up the right-click item and its shortcut in the same place System Settings keeps them.
service="com.simondiff.movr - $(plutil -extract NSServices.0.NSMenuItem.default raw Resources/Info.plist) - moveTo"
settings="$(mktemp)"
defaults export pbs "$settings"
edit() { /usr/libexec/PlistBuddy -c "$1" "$settings" >/dev/null 2>&1; }
entry=":NSServicesStatus:'$service'"
if ! edit "Print $entry"; then
    edit "Add :NSServicesStatus dict" || true
    edit "Add $entry dict"
    # Explicitly on, in case macOS leaves it off.
    edit "Add $entry:presentation_modes dict"
    edit "Add $entry:presentation_modes:ContextMenu bool true"
    edit "Add $entry:presentation_modes:ServicesMenu bool true"
fi
# ^ is Control and @ is Command. Info.plist can only ask for Command and Shift.
# FinderActive is the list of Preview pane buttons that are switched on.
# Done once, so that anything changed or removed in System Settings stays that way.
if [ "$(defaults read com.simondiff.movr appliedDefaults 2>/dev/null)" != 1 ]; then
    edit "Add $entry:key_equivalent string ^@m" || true
    edit "Add :FinderActive dict" || true
    edit "Add :FinderActive:APPEXTENSION-com.simondiff.movr.quickaction bool true" || true
    defaults write com.simondiff.movr appliedDefaults -bool true
fi
defaults import pbs "$settings"
rm -f "$settings"
/System/Library/CoreServices/pbs -update

echo "Installed $app"
echo "Open Movr to see how to use it from Finder."
open "$app"
