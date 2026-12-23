#!/bin/bash
# Removes Movr and everything it adds to Finder.
set -euo pipefail

lsregister="/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister"

pkill -x Movr || true
# Earlier versions were installed in ~/Applications.
for app in /Applications/Movr.app "$HOME/Applications/Movr.app"; do
    if [ -d "$app" ]; then
        pluginkit -r "$app/Contents/PlugIns/MovrQuickAction.appex" 2>/dev/null || true
        "$lsregister" -u "$app" || true
        rm -rf "$app"
    fi
done
/System/Library/CoreServices/pbs -update

defaults delete com.simondiff.movr 2>/dev/null || true

echo "Movr removed."
echo "If its button is still in Finder's toolbar, hold Command and drag it out."
