#!/bin/bash
# Removes Undrag and everything it adds to Finder.
set -euo pipefail

lsregister="/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister"

pkill -x Undrag || true
app="/Applications/Undrag.app"
if [ -d "$app" ]; then
    pluginkit -r "$app/Contents/PlugIns/UndragQuickAction.appex" 2>/dev/null || true
    "$lsregister" -u "$app" || true
    rm -rf "$app"
fi
/System/Library/CoreServices/pbs -update

defaults delete app.undrag 2>/dev/null || true

echo "Undrag removed."
echo "If its button is still in Finder's toolbar, hold Command and drag it out."
